<?php

namespace App\Services;

use App\Models\Earning;
use App\Models\Order;
use App\Models\OrderOffer;
use App\Models\Product;
use App\Models\Setting;
use App\Models\User;
use Illuminate\Support\Facades\DB;

/** Moves an order from one status to the next, with its money, stock and driver. */
class OrderFlow
{
    /** What may follow each status; nothing follows a finished order. */
    private const NEXT = [
        'scheduled' => ['pending', 'preparing', 'cancelled'],
        'pending' => ['preparing', 'ready', 'enroute', 'cancelled', 'failed'],
        'preparing' => ['ready', 'enroute', 'delivered', 'cancelled', 'failed'],
        'ready' => ['enroute', 'delivered', 'cancelled', 'failed'],
        'enroute' => ['delivered', 'failed'],
    ];

    public function __construct(private WalletService $wallet, private Dispatch $dispatch, private Firebase $firebase) {}

    public function record(Order $order, ?string $reason = null): void
    {
        $order->statuses()->create(['name' => $order->status, 'reason' => $reason]);
    }

    public function move(Order $order, string $status, ?string $reason = null): Order
    {
        $changed = DB::transaction(function () use ($order, $status, $reason) {
            $o = Order::lockForUpdate()->findOrFail($order->id);
            if ($o->status === $status) {
                return false;
            }
            abort_unless(in_array($status, self::NEXT[$o->status] ?? [], true), 400, "Order can not go from {$o->status} to {$status}");

            $o->status = $status;
            if ($reason && $status === 'cancelled') {
                $o->cancel_reason = $reason;
            }
            if ($status === 'delivered') {
                $this->settle($o);
            }
            if (in_array($status, ['cancelled', 'failed'], true)) {
                $this->undo($o);
            }
            $o->save();
            $this->record($o, $reason);

            return true;
        });

        $order->refresh();
        if ($changed) {
            $this->publish($order);
            if ($status === 'ready' && ! $order->driver_id && ($order->delivery_address_id || $order->type === 'package')) {
                $this->dispatch->offer($order);
                $order->refresh();
            }
        }

        return $order;
    }

    /** Push message about the new status. The app reads the status itself from GET live/order/{code}. */
    public function publish(Order $order): void
    {
        if ($order->isFinished()) {
            OrderOffer::where('order_id', $order->id)->delete();
        }
        $data = ['is_order' => '1', 'order_id' => (string) $order->id, 'status' => $order->status];
        $this->firebase->notifyTopic((string) $order->user_id, "Order #{$order->code}", 'Your order is now '.$order->status, $data);
        if ($order->status === 'pending' && $order->vendor_id) {
            $this->firebase->notifyTopic("v_{$order->vendor_id}", 'New order', "Order #{$order->code} has been placed", $data);
        }
    }

    private function settle(Order $o): void
    {
        $cash = $o->payment_status !== 'successful';
        $o->payment_status = 'successful';

        // Shares of the total: driver, vendor, and what is left is the platform's.
        if ($o->isTaxi()) {
            $o->commission = round(($o->total - $o->tip) * (float) Setting::get('taxi_commission', 10) / 100, 2);
            $driver = $o->total - $o->commission;
            $vendor = 0;
        } else {
            $goods = $o->type === 'package' ? $o->sub_total - $o->delivery_fee : $o->sub_total;
            $o->commission = round($goods * ($o->vendor?->commission ?? 0) / 100, 2);
            $driver = $o->driver_id ? round($o->delivery_fee * (float) Setting::get('driver_delivery_share', 100) / 100, 2) + $o->tip : 0;
            $vendor = max(0, $goods - $o->commission);
        }

        // With cash the driver (or the shop, on pickup) already holds the whole amount,
        // so their earning goes down by the part that belongs to someone else.
        if ($o->driver_id) {
            $this->earn(['user_id' => $o->driver_id], $cash ? $driver - $o->total : $driver);
            $this->earn(['vendor_id' => $o->vendor_id], $vendor);
        } else {
            $this->earn(['vendor_id' => $o->vendor_id], $cash ? $vendor - $o->total : $vendor);
        }

        $customer = $o->user;
        if (Setting::get('enable_loyalty', '1') === '1') {
            $points = round($o->total * (float) Setting::get('amount_to_point', 1), 2);
            $lp = $customer->loyaltyPoint()->firstOrCreate([]);
            $lp->increment('points', $points);
            $lp->reports()->create(['order_id' => $o->id, 'points' => $points, 'amount' => $o->total, 'is_credit' => true]);
        }

        $bonus = (float) Setting::get('refer_amount', 0);
        $first = ! Order::where('user_id', $customer->id)->where('status', 'delivered')->where('id', '!=', $o->id)->exists();
        if ($first && $bonus > 0 && Setting::get('enable_refer', '1') === '1' && $customer->referred_by && ($by = User::find($customer->referred_by))) {
            $this->wallet->credit($by, $bonus, 'Referral bonus');
        }
    }

    private function earn(array $owner, float $amount): void
    {
        if (! reset($owner) || $amount == 0) {
            return;
        }
        $row = Earning::firstOrCreate($owner);
        Earning::whereKey($row->id)->lockForUpdate()->first()->increment('amount', round($amount, 2));
    }

    /** Puts stock back and returns money that was already paid. */
    private function undo(Order $o): void
    {
        foreach ($o->products as $line) {
            Product::whereKey($line->product_id)->whereNotNull('available_qty')->increment('available_qty', $line->quantity);
        }
        if ($o->payment_status === 'successful') {
            $this->wallet->credit($o->user, $o->total, "Refund for order #{$o->code}");
            $o->payment_status = 'refunded';
        } else {
            $o->payment_status = 'cancelled';
        }
    }
}
