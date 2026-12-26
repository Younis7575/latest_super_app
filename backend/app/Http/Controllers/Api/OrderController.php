<?php

namespace App\Http\Controllers\Api;

use App\Models\DeliveryAddress;
use App\Models\Order;
use App\Models\PackageType;
use App\Models\PaymentMethod;
use App\Models\Product;
use App\Models\Review;
use App\Models\Service;
use App\Models\Setting;
use App\Models\User;
use App\Models\Vendor;
use App\Services\Dispatch;
use App\Services\OrderFlow;
use App\Services\Pricing;
use App\Services\WalletService;
use App\Support\Present;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class OrderController extends ApiController
{
    public function __construct(private Pricing $pricing, private OrderFlow $flow, private WalletService $wallet, private Dispatch $dispatch) {}

    /** Customers, drivers and vendors all call /orders; each sees only their own. */
    public function index(Request $r)
    {
        $u = $r->user();
        $q = Order::with(Present::ORDER_WITH);
        match ($u->role) {
            'driver' => $q->where('driver_id', $u->id),
            'manager' => $q->where('vendor_id', $u->vendor_id ?? 0),
            default => $q->where('user_id', $u->id),
        };
        match ($r->query('type')) {
            'assigned' => $q->whereNotIn('status', Order::FINAL),
            'history' => $q->whereIn('status', Order::FINAL),
            default => null,
        };
        $q->when($r->query('status'), fn ($q, $s) => $q->whereIn('status', explode(',', $s)))
            ->when($r->query('vendor_type_id'), fn ($q, $id) => $q->whereHas('vendor', fn ($v) => $v->where('vendor_type_id', $id)));

        return Present::page($q->latest('id')->paginate(self::PER_PAGE), fn ($o) => Present::order($o, $u));
    }

    public function show(int $id, Request $r)
    {
        return Present::order($this->mine($r, $id), $r->user());
    }

    public function track(Request $r)
    {
        $d = $r->validate(['code' => 'required|string']);
        $o = Order::with(Present::ORDER_WITH)->where('code', $d['code'])->where('user_id', $r->user()->id)->first();
        abort_unless($o, 400, 'Order not found');

        return Present::order($o, $r->user());
    }

    // ---- prices before ordering ----

    public function summary(Request $r)
    {
        $vendor = $this->shop($r->input('vendor_id'));
        $lines = $this->pricing->lines($vendor, (array) $r->input('products', []));
        $address = $this->flag($r->input('pickup')) ? null : $this->address($r, $r->input('delivery_address_id'));

        return $this->checkout($this->pricing->summary($vendor, $r->user(), $lines->sum(fn ($l) => $l['price'] * $l['qty']), $address, $r->input('coupon_code'), $this->tip($r->input('tip'))), $r->user());
    }

    public function serviceSummary(Request $r)
    {
        $service = $this->service($r->input('service_id'));
        $line = $this->pricing->serviceLine($service, $r->all());
        $address = $this->address($r, $r->input('delivery_address_id'));
        $this->inRange($service->vendor, $address);

        // A service is done at the address: nothing is delivered, so there is no delivery fee.
        return $this->checkout($this->pricing->summary($service->vendor, $r->user(), $line['sub_total'], null, $r->input('coupon_code'), $this->tip($r->input('tip'))), $r->user());
    }

    public function deliveryFee(Request $r)
    {
        $vendor = $this->shop($r->query('vendor_id'));
        $address = $this->address($r, $r->query('delivery_address_id'));
        abort_unless($address, 400, 'Please select a delivery address');

        return ['delivery_fee' => $this->pricing->deliveryFee($vendor, $address), 'token' => null];
    }

    public function packageSummary(Request $r)
    {
        $s = $this->pricing->package(
            $this->shop($r->input('vendor_id')), PackageType::findOrFail($r->input('package_type_id')),
            $this->stopAddresses($r, (array) $r->input('stops', [])), (float) $r->input('weight', 0), $r->user(), $r->input('coupon_code')
        );
        $s['coupon'] = $s['coupon'] ? Present::coupon($s['coupon'], $r->user()) : null;

        return $s + ['token' => null];
    }

    public function packageVendors(Request $r)
    {
        $d = $r->validate(['vendor_type_id' => 'nullable|integer', 'package_type_id' => 'required|integer', 'locations' => 'nullable|array']);
        $q = Present::vendorQuery(Vendor::active())
            ->whereHas('packageTypePricings', fn ($p) => $p->where('package_type_id', $d['package_type_id'])->where('is_active', true))
            ->when($d['vendor_type_id'] ?? null, fn ($q, $id) => $q->where('vendor_type_id', $id));

        return ['vendors' => $q->get()->map(fn ($v) => Present::vendor($v, true))];
    }

    // ---- placing an order ----

    public function store(Request $r)
    {
        $orders = DB::transaction(function () use ($r) {
            if (is_array($r->input('data'))) {
                return collect($r->input('data'))->map(fn ($part) => $this->placeProducts($r, $part + $r->except('data')));
            }

            return collect([match ($r->input('type')) {
                'package' => $this->placePackage($r),
                'service' => $this->placeService($r),
                'prescription' => $this->placePrescription($r),
                default => $this->placeProducts($r, $r->all()),
            }]);
        });
        abort_if($orders->isEmpty(), 400, 'Your cart is empty');
        $orders->each(fn ($o) => $this->flow->publish($o));
        // "Auto move to ready" of the store app: the parcel goes to the drivers without a press.
        $orders->filter(fn ($o) => $o->type === 'package' && $o->status === 'pending' && $o->vendor->packageTypePricings()->where('package_type_id', $o->package_type_id)->where('auto_assignment', true)->exists())
            ->each(fn ($o) => $this->flow->move($o, 'ready'));

        return $this->ok('Order placed successfully', ['link' => '', 'code' => $orders->first()->code]);
    }

    private function placeProducts(Request $r, array $in): Order
    {
        $vendor = $this->shop($in['vendor_id'] ?? null);
        abort_unless($vendor->is_open, 400, "{$vendor->name} is closed at the moment");
        $lines = $this->pricing->lines($vendor, (array) ($in['products'] ?? []));
        $sub = $lines->sum(fn ($l) => $l['price'] * $l['qty']);
        abort_if($vendor->min_order && $sub < $vendor->min_order, 400, "The minimum order is {$vendor->min_order}");
        abort_if($vendor->max_order && $sub > $vendor->max_order, 400, "The maximum order is {$vendor->max_order}");

        $address = $this->address($r, $in['delivery_address_id'] ?? null);
        abort_if(! $address && ! $vendor->pickup, 400, 'Please select a delivery address');
        abort_if($address && ! $vendor->delivery, 400, 'This vendor does not deliver');
        $price = $this->pricing->summary($vendor, $r->user(), $sub, $address, $in['coupon_code'] ?? null, $this->tip($in['tip'] ?? 0));

        $order = $this->create($r, $vendor->vendorType->slug, $vendor, $price, $in, ['delivery_address_id' => $address?->id]);
        foreach ($lines as $l) {
            if ($l['product']->available_qty !== null) {
                $taken = Product::whereKey($l['product']->id)->where('available_qty', '>=', $l['qty'])->decrement('available_qty', $l['qty']);
                abort_unless($taken, 400, "{$l['product']->name} does not have enough stock");
            }
            $order->products()->create(['product_id' => $l['product']->id, 'quantity' => $l['qty'], 'price' => $l['price'], 'options' => $l['options']]);
        }

        return $order;
    }

    private function placeService(Request $r): Order
    {
        $service = $this->service($r->input('service_id'));
        $line = $this->pricing->serviceLine($service, $r->all());
        $address = $this->address($r, $r->input('delivery_address_id'));
        abort_if($service->location && ! $address, 400, 'Please select an address');
        $this->inRange($service->vendor, $address);
        $price = $this->pricing->summary($service->vendor, $r->user(), $line['sub_total'], null, $r->input('coupon_code'), $this->tip($r->input('tip')));
        $order = $this->create($r, 'service', $service->vendor, $price, $r->all(), ['delivery_address_id' => $address?->id]);
        $order->orderService()->create(['service_id' => $service->id, 'hours' => $line['qty'], 'price' => $line['unit'], 'options' => $line['options'] ?: null]);

        return $order;
    }

    private function placePackage(Request $r): Order
    {
        $vendor = $this->shop($r->input('vendor_id'));
        $type = PackageType::findOrFail($r->input('package_type_id'));
        $stops = (array) $r->input('stops', []);
        $addresses = $this->stopAddresses($r, $stops);
        $price = $this->pricing->package($vendor, $type, $addresses, (float) $r->input('weight', 0), $r->user(), $r->input('coupon_code'));
        $order = $this->create($r, 'package', $vendor, $price, $r->all(), [
            'package_type_id' => $type->id,
            'weight' => $r->input('weight'), 'width' => $r->input('width'), 'length' => $r->input('length'), 'height' => $r->input('height'),
            'payer' => $this->flag($r->input('payer', 1)),
        ]);
        foreach ($addresses as $i => $a) {
            $s = array_values($stops)[$i];
            $order->stops()->create([
                'delivery_address_id' => $a->id,
                'name' => Str::limit((string) data_get($s, 'name'), 250), 'phone' => Str::limit((string) data_get($s, 'phone'), 30), 'note' => Str::limit((string) data_get($s, 'note'), 250),
            ]);
        }

        return $order;
    }

    /** The pharmacy prices a prescription afterwards, so it starts at the delivery fee. */
    private function placePrescription(Request $r): Order
    {
        $r->validate(['photos' => 'nullable|array|max:10', 'photos.*' => 'image|max:8192', 'photo' => 'nullable|image|max:8192']);
        $vendor = $this->shop($r->input('vendor_id'));
        $address = $this->address($r, $r->input('delivery_address_id'));
        $files = $this->images($r, 'prescriptions');
        if ($r->hasFile('photo')) {
            $files[] = $r->file('photo')->store('prescriptions', 'public');
        }
        abort_if($files === [], 400, 'Please attach a photo of the prescription');
        $price = $this->pricing->summary($vendor, $r->user(), 0, $address, null);

        return $this->create($r, 'pharmacy', $vendor, $price, $r->all(), [
            'delivery_address_id' => $address?->id, 'photo' => $files[0],
            'attachments' => array_map(fn ($f) => ['path' => $f, 'type' => 'prescription'], $files),
        ]);
    }

    private function create(Request $r, string $type, Vendor $vendor, array $price, array $in, array $extra): Order
    {
        $method = isset($in['payment_method_id']) ? PaymentMethod::where('is_active', true)->find($in['payment_method_id']) : null;
        abort_unless($method || $type === 'pharmacy', 400, 'Please select a payment method');
        $order = Order::create($extra + [
            'code' => self::code(), 'verification_code' => (string) random_int(1000, 9999),
            'type' => $type, 'status' => 'pending', 'user_id' => $r->user()->id, 'vendor_id' => $vendor->id,
            'payment_method_id' => $method?->id, 'coupon_id' => $price['coupon']?->id,
            'note' => Str::limit((string) ($in['note'] ?? ''), 1000) ?: null,
            'sub_total' => $price['sub_total'], 'discount' => $price['discount'] + ($price['delivery_discount'] ?? 0),
            'delivery_fee' => $price['delivery_fee'], 'tax' => $price['tax'], 'tax_rate' => $price['tax_rate'], 'tip' => $price['tip'] ?? 0,
            'total' => round($price['total'] + ($price['tip'] ?? 0), 2),
            'pickup_date' => ($in['pickup_date'] ?? null) ?: null, 'pickup_time' => ($in['pickup_time'] ?? null) ?: null,
        ]);
        $this->pay($order, $method);
        $this->flow->record($order);

        return $order;
    }

    public static function code(): string
    {
        do {
            $code = strtoupper(Str::random(10));
        } while (Order::where('code', $code)->exists());

        return $code;
    }

    /** Wallet orders are paid at once; cash is collected on delivery. */
    private function pay(Order $order, ?PaymentMethod $method): void
    {
        if ($method?->slug === 'wallet' && $order->total > 0) {
            $this->wallet->debit($order->user, $order->total, "Payment for order #{$order->code}");
            $order->update(['payment_status' => 'successful']);
        } elseif ($method && ! $method->is_cash) {
            abort(400, "{$method->name} is not connected yet");
        }
    }

    // ---- changing an order ----

    public function update(int $id, Request $r)
    {
        $u = $r->user();
        $order = $this->mine($r, $id);
        $status = $r->input('status');

        if ($u->role === 'client') {
            if ($r->filled('payment_method_id')) {
                return $this->changePayment($order, $r);
            }
            abort_unless($status === 'cancelled', 403, 'You can only cancel this order');
            abort_unless(Present::cancellable($order), 400, 'This order can no longer be cancelled');
        }
        if ($u->role === 'manager' && $r->filled('driver_id')) {
            $driver = User::where('role', 'driver')->where('is_active', true)->find($r->input('driver_id'));
            abort_unless($driver && ($driver->vendor_id === null || $driver->vendor_id === $order->vendor_id), 400, 'Driver not found');
            abort_unless($this->dispatch->assign($order, $driver), 400, 'This order already has a driver');
        }
        if ($u->role === 'driver') {
            abort_unless(in_array($status, $order->isTaxi() ? ['ready', 'enroute', 'delivered', 'cancelled', 'failed'] : ['enroute', 'delivered', 'failed'], true), 403, 'You can not set this status');
            if ($r->hasFile('signature')) {
                $r->validate(['signature' => 'image|max:8192']);
                $order->update(['attachments' => [...($order->attachments ?? []), ['path' => $r->file('signature')->store('proofs', 'public'), 'type' => $r->input('proof_type', 'signature')]]]);
            }
        }
        if (filled($status)) {
            $this->flow->move($order, $status, Str::limit((string) $r->input('reason'), 250) ?: null);
        }

        return $this->ok('Order updated', ['order' => Present::order($order->fresh(Present::ORDER_WITH), $u)]);
    }

    private function changePayment(Order $order, Request $r)
    {
        abort_if($order->isFinished() || $order->payment_status !== 'pending', 400, 'This order is already paid or finished');
        $method = PaymentMethod::where('is_active', true)->findOrFail($r->input('payment_method_id'));
        DB::transaction(function () use ($order, $method) {
            $o = Order::lockForUpdate()->findOrFail($order->id);
            abort_if($o->payment_status !== 'pending', 400, 'This order is already paid');
            $o->update(['payment_method_id' => $method->id]);
            $this->pay($o, $method);
        });

        return $this->ok('Payment updated', ['link' => '', 'order' => Present::order($order->fresh(Present::ORDER_WITH), $r->user())]);
    }

    public function verifyStop(int $id, Request $r)
    {
        $r->validate(['signature' => 'nullable|image|max:8192']);
        $order = Order::where('driver_id', $r->user()->id)->whereHas('stops', fn ($q) => $q->whereKey($id))->firstOrFail();
        $stop = $order->stops()->findOrFail($id);
        $files = $stop->attachments ?? [];
        if ($r->hasFile('signature')) {
            $files[] = ['path' => $r->file('signature')->store('proofs', 'public'), 'type' => $r->input('proof_type', 'signature')];
        }
        $stop->update(['verified' => true, 'attachments' => $files]);

        return $this->ok('Stop verified', ['order' => Present::order($order->fresh(Present::ORDER_WITH), $r->user())]);
    }

    public function rate(Request $r)
    {
        $d = $r->validate(['order_id' => 'required|integer', 'vendor_id' => 'nullable|integer', 'driver_id' => 'nullable|integer', 'user_id' => 'nullable|integer', 'rating' => 'required|numeric|between:0,5', 'review' => 'nullable|string|max:1000']);
        $u = $r->user();
        $order = $this->mine($r, $d['order_id']);
        abort_unless($order->status === 'delivered', 400, 'You can rate this once the order is complete');
        $target = match (true) {
            $u->role === 'driver' => ['client_id' => $order->user_id],
            isset($d['driver_id']) => ['driver_id' => $order->driver_id],
            default => ['vendor_id' => $order->vendor_id],
        };
        abort_unless(reset($target), 400, 'Nothing to rate');
        Review::updateOrCreate(['user_id' => $u->id, 'order_id' => $order->id] + $target, ['rating' => max(1, (int) round($d['rating'])), 'review' => $d['review'] ?? '']);

        return $this->ok('Thank you for your rating');
    }

    // ---- helpers ----

    private function mine(Request $r, int $id): Order
    {
        $u = $r->user();
        $o = Order::with(Present::ORDER_WITH)->findOrFail($id);
        $allowed = match ($u->role) {
            'driver' => $o->driver_id === $u->id,
            'manager' => $u->vendor_id && $o->vendor_id === $u->vendor_id,
            default => $o->user_id === $u->id,
        };
        abort_unless($allowed, 404, 'Order not found');

        return $o;
    }

    private function shop(mixed $id): Vendor
    {
        $v = Vendor::active()->with('vendorType')->find((int) $id);
        abort_unless($v, 400, 'This vendor is not available');

        return $v;
    }

    private function service(mixed $id): Service
    {
        $s = Service::active()->with('vendor.vendorType')->find((int) $id);
        abort_unless($s, 400, 'This service is not available');

        return $s;
    }

    private function address(Request $r, mixed $id): ?DeliveryAddress
    {
        if (blank($id) || $id === 'null') {
            return null;
        }
        $a = DeliveryAddress::where('user_id', $r->user()->id)->find((int) $id);
        abort_unless($a, 400, 'Delivery address not found');

        return $a;
    }

    private function inRange(Vendor $v, ?DeliveryAddress $a): void
    {
        if ($a) {
            $this->pricing->deliveryFee($v, $a);
        }
    }

    /** @return Collection<int, DeliveryAddress> */
    private function stopAddresses(Request $r, array $stops): Collection
    {
        abort_if(count($stops) > 2 + (int) Setting::get('parcel_max_stops', 3), 400, 'Too many stops');

        return collect(array_values($stops))->map(function ($s) use ($r) {
            $a = $this->address($r, is_array($s) ? (data_get($s, 'stop_id') ?? data_get($s, 'id')) : $s);
            abort_unless($a, 400, 'Please select an address for every stop');

            return $a;
        });
    }

    private function tip(mixed $v): float
    {
        return is_numeric($v) ? round(max(0, min(100000, (float) $v)), 2) : 0;
    }

    private function checkout(array $s, User $u): array
    {
        $s['coupon'] = $s['coupon'] ? Present::coupon($s['coupon'], $u) : null;

        return $s + ['fees' => [], 'total_fee' => 0, 'token' => null, 'delivery_fee_token' => null];
    }
}
