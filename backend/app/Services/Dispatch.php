<?php

namespace App\Services;

use App\Models\Order;
use App\Models\OrderOffer;
use App\Models\Setting;
use App\Models\User;
use App\Support\Geo;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;

/** Finds a driver for a ride or a delivery. */
class Dispatch
{
    public function __construct(private Firebase $firebase) {}

    /** Offers the order to one driver, who gets the app's accept/reject alert (GET live/me). */
    public function offer(Order $order): ?User
    {
        if ($order->driver_id || $order->isFinished() || Setting::get('auto_dispatch', '1') !== '1') {
            return null;
        }
        if ($old = OrderOffer::where('order_id', $order->id)->first()) {
            if ($old->expires_at->isFuture()) {
                return User::find($old->driver_id);
            }
            // No answer in time: the next driver gets a chance.
            $this->skip($order, $old->driver_id);
            $old->delete();
        }
        OrderOffer::where('expires_at', '<', now()->subHour())->delete();
        $driver = $this->candidates($order)->whereNotIn('id', $this->skipped($order))
            ->whereNotIn('id', OrderOffer::where('expires_at', '>', now())->select('driver_id'))
            ->orderByRaw('(select max(o.updated_at) from orders o where o.driver_id = users.id)')->first();

        return $driver && $this->put($order, $driver) ? $driver : null;
    }

    /** The alert for this driver now. An order nobody has taken yet is offered to a driver who comes online later. */
    public function offerFor(User $driver): ?array
    {
        $mine = OrderOffer::where('driver_id', $driver->id)->first();
        if ($mine && $mine->expires_at->isFuture()) {
            $o = Order::find($mine->order_id);

            return $o && ! $o->driver_id && ! $o->isFinished() ? $mine->alert : null;
        }
        if ($mine && ($o = Order::find($mine->order_id))) {
            $this->offer($o);
        }
        if (Setting::get('auto_dispatch', '1') !== '1') {
            return null;
        }
        $waiting = Order::whereNull('driver_id')->where('created_at', '>', now()->subDay())
            ->where(fn ($q) => $q->where(fn ($t) => $t->where('type', 'taxi')->where('status', 'pending'))
                ->orWhere(fn ($t) => $t->where('type', '!=', 'taxi')->where('status', 'ready')->where(fn ($w) => $w->whereNotNull('delivery_address_id')->orWhere('type', 'package'))))
            ->whereNotIn('id', OrderOffer::where('expires_at', '>', now())->select('order_id'))
            ->oldest('id')->limit(20)->get();
        foreach ($waiting as $o) {
            if (! in_array($driver->id, $this->skipped($o)) && $this->candidates($o)->whereKey($driver->id)->exists() && $this->put($o, $driver)) {
                return OrderOffer::where('driver_id', $driver->id)->first()?->alert;
            }
        }

        return null;
    }

    private function put(Order $order, User $driver): bool
    {
        try {
            DB::transaction(function () use ($order, $driver) {
                OrderOffer::where('expires_at', '<=', now())->where(fn ($q) => $q->where('order_id', $order->id)->orWhere('driver_id', $driver->id))->delete();
                // A few seconds longer than the countdown on the driver's screen.
                OrderOffer::create(['order_id' => $order->id, 'driver_id' => $driver->id, 'alert' => $this->alert($order), 'expires_at' => now()->addSeconds((int) Setting::get('alert_duration', 20) + 10)]);
            });
        } catch (UniqueConstraintViolationException) {
            return false; // Somebody was faster.
        }
        $this->firebase->notifyTopic((string) $driver->id, 'New order', "Order #{$order->code} is waiting for you");

        return true;
    }

    private function skipped(Order $order): array
    {
        return cache()->get("order-rejected-{$order->id}", []);
    }

    private function skip(Order $order, int $driver): void
    {
        cache()->put("order-rejected-{$order->id}", array_values(array_unique([...$this->skipped($order), $driver])), now()->addMinutes(5));
    }

    public function candidates(Order $order)
    {
        $max = max(1, (int) Setting::get('max_driver_orders', 1));

        return User::where('role', 'driver')->where('is_active', true)->where('is_online', true)
            ->has('assignedOrders', '<', $max)
            ->when(
                $order->isTaxi(),
                fn ($q) => $q->where('driver_type', 'taxi')
                    ->whereHas('activeVehicle', fn ($v) => $v->where('verified', true)->where('vehicle_type_id', $order->taxiOrder->vehicle_type_id)),
                fn ($q) => $q->where(fn ($w) => $w->whereNull('driver_type')->orWhere('driver_type', '!=', 'taxi'))
                    ->where(fn ($w) => $w->whereNull('vendor_id')->orWhere('vendor_id', $order->vendor_id))
            );
    }

    /** False when somebody else already took it. */
    public function assign(Order $order, User $driver): bool
    {
        $ok = DB::transaction(function () use ($order, $driver) {
            $o = Order::lockForUpdate()->findOrFail($order->id);
            if ($o->isFinished() || ($o->driver_id && $o->driver_id !== $driver->id)) {
                return false;
            }
            $o->driver_id = $driver->id;
            if ($o->isTaxi() && $o->status === 'pending') {
                $o->status = 'preparing';
                $o->statuses()->create(['name' => 'preparing']);
            }
            $o->save();

            return true;
        });
        $order->refresh();
        if ($ok) {
            OrderOffer::where('order_id', $order->id)->delete();
            app(OrderFlow::class)->publish($order);
        }

        return $ok;
    }

    public function reject(Order $order, User $driver): void
    {
        if (OrderOffer::where(['order_id' => $order->id, 'driver_id' => $driver->id])->delete()) {
            $this->skip($order, $driver->id);
            $this->offer($order);
        }
    }

    /** The alert the driver app shows; places are JSON strings on purpose. */
    private function alert(Order $order): array
    {
        $place = fn ($lat, $lng, $address, $km = null) => json_encode(['lat' => $lat, 'long' => $lng, 'address' => $address, 'city' => '', 'state' => '', 'country' => '', 'distance' => $km]);
        $base = ['id' => $order->id, 'code' => $order->code, 'amount' => (string) $order->total, 'total' => (string) $order->total, 'status' => $order->status, 'range' => 0, 'sent_at' => time()];

        if ($t = $order->taxiOrder) {
            return $base + [
                'vehicle_type_id' => $t->vehicle_type_id,
                'trip_distance' => $t->trip_distance,
                'earth_distance' => $t->trip_distance,
                'pickup' => $place($t->pickup_latitude, $t->pickup_longitude, $t->pickup_address, 0),
                'dropoff' => $place($t->dropoff_latitude, $t->dropoff_longitude, $t->dropoff_address, $t->trip_distance),
            ];
        }
        $v = $order->vendor;
        $from = $order->stops->first()?->deliveryAddress;
        $to = $order->stops->last()?->deliveryAddress ?? $order->deliveryAddress;
        [$lat, $lng, $address] = $from ? [$from->latitude, $from->longitude, $from->address] : [$v->latitude, $v->longitude, $v->address];
        $km = $to ? Geo::roadKm($lat, $lng, $to->latitude, $to->longitude) : 0;

        return ['amount' => (string) $order->delivery_fee] + $base + [
            'vendor_id' => $order->vendor_id,
            'is_parcel' => $order->type === 'package' ? 'true' : 'false',
            'package_type' => (string) $order->packageType?->name, // The app does not take null here.
            'earth_distance' => $km,
            'pickup' => $place($lat, $lng, $address, 0),
            'dropoff' => $to ? $place($to->latitude, $to->longitude, $to->address, $km) : null,
        ];
    }
}
