<?php

namespace App\Services;

use App\Models\Coupon;
use App\Models\DeliveryAddress;
use App\Models\Option;
use App\Models\PackageType;
use App\Models\Product;
use App\Models\Service;
use App\Models\Setting;
use App\Models\User;
use App\Models\VehicleType;
use App\Models\Vendor;
use App\Support\Geo;
use Illuminate\Support\Collection;

/** Every price is worked out here from the database; totals sent by the app are ignored. */
class Pricing
{
    public function coupon(?string $code, User $user, int $vendorTypeId, ?int $vendorId, float $amount): ?Coupon
    {
        if (blank($code)) {
            return null;
        }
        $c = Coupon::where('code', $code)->where('is_active', true)->first();
        abort_unless($c, 400, 'Coupon not found');
        abort_if($c->isExpired(), 400, 'Coupon has expired');
        abort_if($c->usesLeft($user) < 1, 400, 'You have already used this coupon');
        abort_if($c->vendor_type_id && $c->vendor_type_id !== $vendorTypeId, 400, 'Coupon is not valid for this order');
        abort_if($c->vendor_id && $c->vendor_id !== $vendorId, 400, 'Coupon is not valid for this vendor');
        abort_if($c->min_order_amount && $amount < $c->min_order_amount, 400, 'Order amount is too low for this coupon');

        return $c;
    }

    public function discount(?Coupon $c, float $amount): float
    {
        if (! $c) {
            return 0;
        }
        $d = $c->percentage ? $amount * $c->discount / 100 : $c->discount;

        return round(min($d, $amount, $c->max_coupon_amount ?: INF), 2);
    }

    /** Cart lines with the price each one really costs. */
    public function lines(Vendor $vendor, array $items): Collection
    {
        abort_if($items === [], 400, 'Your cart is empty');

        return collect($items)->map(function ($item) use ($vendor) {
            $id = (int) (data_get($item, 'product.id') ?? data_get($item, 'product_id'));
            $product = Product::active()->where('vendor_id', $vendor->id)->find($id);
            abort_unless($product, 400, 'A product in your cart is no longer available');
            $qty = (int) data_get($item, 'selected_qty', 1);
            abort_if($qty < 1 || $qty > 9999, 400, 'Invalid quantity');
            abort_if($product->available_qty !== null && $qty > $product->available_qty, 400, "{$product->name} does not have enough stock");

            $options = $this->options($item, fn ($q) => $q->where('product_id', $product->id));
            $extra = (float) $options->sum('price');
            $price = $product->plus_option || $options->isEmpty() ? $product->sellPrice() + $extra : $extra;

            return ['product' => $product, 'qty' => $qty, 'price' => round($price, 2), 'options' => $options->pluck('name')->implode(', ') ?: null];
        });
    }

    private function options(array $item, callable $owner): Collection
    {
        $ids = array_filter(array_map('intval', (array) data_get($item, 'options_ids', [])));

        return $ids === [] ? collect() : Option::whereIn('id', $ids)
            ->whereHas('optionGroup', fn ($q) => $owner($q)->where('is_active', true))->get();
    }

    public function deliveryFee(Vendor $vendor, DeliveryAddress $to): float
    {
        $km = Geo::roadKm($vendor->latitude ?? 0, $vendor->longitude ?? 0, $to->latitude, $to->longitude);
        abort_if($vendor->delivery_range > 0 && $km > $vendor->delivery_range, 400, 'Delivery address is out of range');

        return round($vendor->base_delivery_fee + $vendor->delivery_fee * ($vendor->charge_per_km ? $km : 1), 2);
    }

    /** Shared by product and service checkouts. */
    public function summary(Vendor $vendor, User $user, float $subTotal, ?DeliveryAddress $to, ?string $couponCode, float $tip = 0): array
    {
        $coupon = $this->coupon($couponCode, $user, $vendor->vendor_type_id, $vendor->id, $subTotal);
        $delivery = $to ? $this->deliveryFee($vendor, $to) : 0.0;
        $discount = $coupon?->for_delivery ? 0.0 : $this->discount($coupon, $subTotal);
        $deliveryDiscount = $coupon?->for_delivery ? $this->discount($coupon, $delivery) : 0.0;
        $tax = round(($subTotal - $discount) * $vendor->tax / 100, 2);
        $total = round($subTotal - $discount + $delivery - $deliveryDiscount + $tax, 2);

        return [
            'sub_total' => round($subTotal, 2),
            'discount' => $discount,
            'delivery_discount' => $deliveryDiscount,
            'delivery_fee' => $delivery,
            'tax' => $tax,
            'tax_rate' => $vendor->tax,
            'tip' => $tip,
            'total' => $total,
            'total_with_tip' => round($total + $tip, 2),
            'coupon' => $coupon,
        ];
    }

    public function serviceLine(Service $service, array $input): array
    {
        $qty = max(1, min(999, (int) ($input['hours'] ?? $input['qty'] ?? 1)));
        $options = $this->options($input, fn ($q) => $q->where('service_id', $service->id));
        $unit = round($service->sellPrice(), 2);
        $qty = $service->duration === 'fixed' ? 1 : $qty;

        return [
            'qty' => $qty,
            'unit' => $unit,
            'options' => $options->pluck('name')->implode(', '),
            'sub_total' => round($unit * $qty + (float) $options->sum('price'), 2),
        ];
    }

    /** @param Collection<int, DeliveryAddress> $stops first is the pickup, last the drop-off */
    public function package(Vendor $vendor, PackageType $type, Collection $stops, float $weight, User $user, ?string $couponCode): array
    {
        abort_if($stops->count() < 2, 400, 'Pickup and drop-off are required');
        $p = $vendor->packageTypePricings()->where('package_type_id', $type->id)->where('is_active', true)->first();
        abort_unless($p, 400, 'This vendor does not deliver this package type');

        $km = 0.0;
        for ($i = 1; $i < $stops->count(); $i++) {
            $km += Geo::roadKm($stops[$i - 1]->latitude, $stops[$i - 1]->longitude, $stops[$i]->latitude, $stops[$i]->longitude);
        }
        abort_if($vendor->delivery_range > 0 && $km > $vendor->delivery_range, 400, 'This route is out of the vendor\'s range');

        $packageFee = round($p->base_price + $p->size_price * ($p->price_per_kg ? max(0, $weight) : 1), 2);
        $delivery = round($p->distance_price * ($p->price_per_km ? $km : 1), 2);
        $sub = $packageFee + $delivery;
        $coupon = $this->coupon($couponCode, $user, $vendor->vendor_type_id, $vendor->id, $sub);
        $discount = $this->discount($coupon, $coupon?->for_delivery ? $delivery : $sub);
        $tax = round(($sub - $discount) * $vendor->tax / 100, 2);

        return [
            'distance' => round($km, 2),
            'delivery_fee' => $delivery,
            'package_type_fee' => $packageFee,
            'sub_total' => round($sub, 2),
            'discount' => $discount,
            'tax' => $tax,
            'tax_rate' => $vendor->tax,
            'total' => round($sub - $discount + $tax, 2),
            'coupon' => $coupon,
        ];
    }

    public function ride(VehicleType $type, array $from, array $to): array
    {
        $km = Geo::roadKm($from[0], $from[1], $to[0], $to[1]);
        $minutes = round($km / max(1, (float) Setting::get('driving_speed', 30)) * 60, 2);
        $fare = $type->base_fare + $km * $type->distance_fare + $minutes * $type->time_fare;

        return ['distance' => $km, 'minutes' => $minutes, 'total' => round(max($type->min_fare, $fare), 2)];
    }
}
