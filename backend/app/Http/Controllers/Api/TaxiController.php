<?php

namespace App\Http\Controllers\Api;

use App\Models\Order;
use App\Models\PaymentMethod;
use App\Models\TaxiOrder;
use App\Models\User;
use App\Models\VehicleType;
use App\Models\VendorType;
use App\Services\Dispatch;
use App\Services\OrderFlow;
use App\Services\Pricing;
use App\Services\WalletService;
use App\Support\Present;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class TaxiController extends ApiController
{
    public function __construct(private Pricing $pricing, private OrderFlow $flow, private Dispatch $dispatch, private WalletService $wallet) {}

    public function pricing(Request $r)
    {
        $from = $this->point($r->query('pickup'));
        $to = $this->point($r->query('dropoff'));

        return VehicleType::where('is_active', true)->get()->map(function ($t) use ($from, $to) {
            // `encrypted` comes back with the booking; the fare is worked out again there anyway.
            return ['total' => $this->pricing->ride($t, $from, $to)['total'], 'encrypted' => (string) $t->id] + Present::vehicleType($t);
        });
    }

    public function available(Request $r)
    {
        $r->validate(['latitude' => 'required|numeric', 'longitude' => 'required|numeric']);
        abort_unless(VendorType::where('slug', 'taxi')->where('is_active', true)->exists(), 400, 'Rides are not available here');

        return $this->ok('Rides are available here');
    }

    public function history(Request $r)
    {
        return TaxiOrder::whereHas('order', fn ($q) => $q->where('user_id', $r->user()->id))->latest('id')->limit(30)->get()
            ->unique('dropoff_address')->take(5)
            ->map(fn ($t) => ['name' => $t->dropoff_address, 'address' => $t->dropoff_address, 'latitude' => (float) $t->dropoff_latitude, 'longitude' => (float) $t->dropoff_longitude])->values();
    }

    public function book(Request $r)
    {
        $d = $r->validate([
            'payment_method_id' => 'required|integer', 'vehicle_type_id' => 'required|integer',
            'pickup.lat' => 'required|numeric|between:-90,90', 'pickup.lng' => 'required|numeric|between:-180,180', 'pickup.address' => 'required|string|max:255',
            'dropoff.lat' => 'required|numeric|between:-90,90', 'dropoff.lng' => 'required|numeric|between:-180,180', 'dropoff.address' => 'required|string|max:255',
            'coupon_code' => 'nullable|string', 'tip' => 'nullable', 'pickup_date' => 'nullable|string', 'pickup_time' => 'nullable|string',
        ]);
        $u = $r->user();
        $app = VendorType::where('slug', 'taxi')->where('is_active', true)->first();
        abort_unless($app, 400, 'Rides are not available');
        $type = VehicleType::where('is_active', true)->find($d['vehicle_type_id']);
        abort_unless($type, 400, 'Please select a vehicle');
        $method = PaymentMethod::where('is_active', true)->where('use_taxi', true)->find($d['payment_method_id']);
        abort_unless($method, 400, 'Please select a payment method');
        abort_unless($method->is_cash || $method->slug === 'wallet', 400, "{$method->name} is not connected yet");

        $order = DB::transaction(function () use ($d, $u, $app, $type, $method) {
            User::whereKey($u->id)->lockForUpdate()->first();
            abort_if($this->current($u)->exists(), 400, 'You already have a ride in progress');

            $fare = $this->pricing->ride($type, [(float) $d['pickup']['lat'], (float) $d['pickup']['lng']], [(float) $d['dropoff']['lat'], (float) $d['dropoff']['lng']]);
            $coupon = $this->pricing->coupon($d['coupon_code'] ?? null, $u, $app->id, null, $fare['total']);
            $discount = $this->pricing->discount($coupon, $fare['total']);
            $tip = is_numeric($d['tip'] ?? null) ? round(max(0, (float) $d['tip']), 2) : 0;
            $order = Order::create([
                'code' => OrderController::code(), 'verification_code' => (string) random_int(1000, 9999), 'type' => 'taxi', 'status' => 'pending',
                'user_id' => $u->id, 'payment_method_id' => $method->id, 'coupon_id' => $coupon?->id,
                'sub_total' => $fare['total'], 'discount' => $discount, 'tip' => $tip, 'total' => round($fare['total'] - $discount + $tip, 2),
                'pickup_date' => ($d['pickup_date'] ?? null) ?: null, 'pickup_time' => ($d['pickup_time'] ?? null) ?: null,
            ]);
            $order->taxiOrder()->create([
                'vehicle_type_id' => $type->id,
                'pickup_latitude' => $d['pickup']['lat'], 'pickup_longitude' => $d['pickup']['lng'], 'pickup_address' => $d['pickup']['address'],
                'dropoff_latitude' => $d['dropoff']['lat'], 'dropoff_longitude' => $d['dropoff']['lng'], 'dropoff_address' => $d['dropoff']['address'],
                'base_fare' => $type->base_fare, 'distance_fare' => $type->distance_fare, 'time_fare' => $type->time_fare,
                'trip_distance' => $fare['distance'], 'trip_time' => $fare['minutes'],
            ]);
            if ($method->slug === 'wallet') {
                $this->wallet->debit($u, $order->total, "Payment for ride #{$order->code}");
                $order->update(['payment_status' => 'successful']);
            }
            $this->flow->record($order);

            return $order;
        });
        $this->flow->publish($order);
        $this->dispatch->offer($order);

        return $this->ok('Ride booked successfully', ['link' => '', 'order' => Present::order($order->fresh(Present::ORDER_WITH), $u)]);
    }

    /** The app checks whether the `order` key exists, so it is left out when there is no ride. */
    public function currentRide(Request $r)
    {
        $o = $this->current($r->user())->with(Present::ORDER_WITH)->latest('id')->first();
        // Nobody was free when it was booked: try again while the customer waits.
        if ($o && ! $o->driver_id && $o->status === 'pending' && $this->dispatch->offer($o)) {
            $o = $o->fresh(Present::ORDER_WITH);
        }

        return response()->json($o ? ['order' => Present::order($o, $r->user())] : ['message' => 'No ride in progress']);
    }

    public function cancel(int $id, Request $r)
    {
        $u = $r->user();
        $o = Order::where('type', 'taxi')->where($u->role === 'driver' ? 'driver_id' : 'user_id', $u->id)->findOrFail($id);
        abort_unless(Present::cancellable($o), 400, 'This ride can no longer be cancelled');
        $this->flow->move($o, 'cancelled', $u->role === 'driver' ? 'Cancelled by driver' : 'Cancelled by customer');

        return $this->ok('Ride cancelled');
    }

    public function driverInfo(int $id, Request $r)
    {
        $driver = User::where('role', 'driver')->whereHas('assignedOrders', fn ($q) => $q->where('user_id', $r->user()->id))->findOrFail($id);
        abort_unless($driver->activeVehicle, 400, 'Driver has no active vehicle');

        return ['driver' => Present::publicUser($driver), 'vehicle' => Present::vehicle($driver->activeVehicle)];
    }

    public function accept(Request $r)
    {
        $d = $r->validate(['order_id' => 'required|integer']);
        $driver = $r->user();
        $order = Order::with('taxiOrder')->findOrFail($d['order_id']);
        $fits = $order->driver_id === $driver->id || $this->dispatch->candidates($order)->whereKey($driver->id)->exists();
        abort_unless($fits, 400, 'You can not take this order');
        abort_unless($this->dispatch->assign($order, $driver), 400, 'This order was taken by another driver');

        return $this->ok('Order accepted', ['order' => Present::order($order->fresh(Present::ORDER_WITH), $driver)]);
    }

    public function reject(Request $r)
    {
        $d = $r->validate(['order_id' => 'required|integer']);
        $order = Order::with('taxiOrder')->findOrFail($d['order_id']);
        if (! $order->driver_id) {
            $this->dispatch->reject($order, $r->user());
        }

        return $this->ok('Order rejected');
    }

    private function current(User $u)
    {
        return Order::where('type', 'taxi')->whereNotIn('status', Order::FINAL)->where($u->role === 'driver' ? 'driver_id' : 'user_id', $u->id);
    }

    private function point(mixed $v): array
    {
        $p = explode(',', (string) $v);
        abort_unless(count($p) === 2 && is_numeric($p[0]) && is_numeric($p[1]), 400, 'Invalid location');

        return [(float) $p[0], (float) $p[1]];
    }
}
