<?php

namespace App\Support;

use App\Models;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;

/**
 * Turns models into the exact JSON the Flutter app parses.
 * The app is strict about types (1/0 against true/false, numbers sent as strings),
 * so every cast here is deliberate.
 */
class Present
{
    public static function image(?string $path): string
    {
        if (blank($path)) {
            return url('img/placeholder.png');
        }

        return Str::startsWith($path, ['http://', 'https://']) ? $path : url('storage/'.$path);
    }

    /** Laravel paginator shape; the app reads `data`. */
    public static function page(LengthAwarePaginator $p, callable $map): array
    {
        return $p->through($map)->toArray();
    }

    public static function dates(Model $m): array
    {
        $created = $m->created_at ?? now();
        $updated = $m->updated_at ?? $created;

        return [
            // Without a zone: the app prints this time as it is, it does not convert it.
            'created_at' => $created->format('Y-m-d\TH:i:s'),
            'updated_at' => $updated->format('Y-m-d\TH:i:s'),
            'formatted_date' => $created->format('d M Y'),
            'formatted_updated_date' => $updated->format('d M Y'),
        ];
    }

    public static function currency(): array
    {
        return ['id' => 1, 'code' => Models\Setting::get('currency_code', 'USD'), 'symbol' => Models\Setting::get('currency', '$')];
    }

    /** What other people may see (chat, reviews, a driver looking at a customer). */
    public static function publicUser(Models\User $u): array
    {
        return [
            'id' => $u->id,
            'code' => (string) $u->code,
            'name' => $u->name,
            'email' => '',
            'phone' => (string) $u->phone,
            'raw_phone' => (string) $u->phone,
            'country_code' => (string) $u->country_code,
            'photo' => self::image($u->photo),
            'role_name' => $u->role,
            'rating' => self::userRating($u),
            'type' => $u->type,
            'vendor_id' => $u->vendor_id,
            'is_online' => (int) $u->is_online,
            'wallet_address' => '',
        ];
    }

    public static function user(Models\User $u): array
    {
        $pending = $u->documents()->where('status', 'pending')->exists();

        return array_merge(self::publicUser($u), [
            'email' => (string) $u->email,
            'balance' => (float) ($u->wallet?->balance ?? 0),
            'wallet_address' => (string) $u->wallet?->address,
            'is_taxi_driver' => (int) $u->isTaxiDriver(),
            'has_multiple_vendors' => false,
            'document_requested' => $u->documents()->where('status', 'requested')->exists(),
            'pending_document_approval' => $pending,
            'assigned_orders' => $u->role === 'driver' ? $u->assignedOrders()->count() : 0,
        ]);
    }

    private static function userRating(Models\User $u): float
    {
        if ($u->role !== 'driver') {
            return 5.0;
        }

        return round((float) (Models\Review::where('driver_id', $u->id)->avg('rating') ?? 5), 1);
    }

    public static function vendorType(Models\VendorType $t): array
    {
        return [
            'id' => $t->id,
            'name' => $t->name,
            'description' => (string) $t->description,
            'slug' => $t->slug,
            'color' => $t->color,
            'is_active' => (int) $t->is_active,
            'logo' => self::image($t->logo),
            // The app keeps an empty space for banners, so say yes only when there are some.
            'has_banners' => $t->has_banners && $t->banners()->where('is_active', true)->exists(),
            'is_hub' => (bool) $t->is_hub,
        ] + self::dates($t);
    }

    public static function category(Models\Category $c, bool $withChildren = false): array
    {
        return [
            'id' => $c->id,
            'category_id' => $c->parent_id,
            'name' => $c->name,
            'photo' => self::image($c->photo),
            'color' => $c->color,
            'is_active' => (int) $c->is_active,
            'has_subcategories' => $c->relationLoaded('children') ? $c->children->isNotEmpty() : $c->children()->exists(),
            'vendor_type' => $c->relationLoaded('vendorType') && $c->vendorType ? self::vendorType($c->vendorType) : null,
            'sub_categories' => $withChildren ? $c->children->where('is_active', true)->map(fn ($x) => self::category($x))->values() : null,
        ];
    }

    public static function menu(Models\Menu $m): array
    {
        return ['id' => $m->id, 'name' => $m->name, 'vendor_id' => $m->vendor_id, 'photo' => self::image($m->photo), 'is_active' => (int) $m->is_active];
    }

    /** Relations and aggregates every vendor card needs. */
    public static function vendorQuery(Builder $q): Builder
    {
        return $q->with('vendorType')->withAvg('reviews', 'rating')->withCount('reviews');
    }

    public static function vendor(Models\Vendor $v, bool $full = false): array
    {
        $rating = $v->reviews_avg_rating ?? ($v->reviews_count === null ? $v->reviews()->avg('rating') : null);
        $data = [
            'id' => $v->id,
            'vendor_type_id' => $v->vendor_type_id,
            'vendor_type' => self::vendorType($v->vendorType),
            'name' => $v->name,
            'description' => (string) $v->description,
            'base_delivery_fee' => $v->base_delivery_fee,
            'delivery_fee' => $v->delivery_fee,
            'delivery_range' => $v->delivery_range,
            'distance' => isset($v->distance) ? round($v->distance, 2) : null,
            'tax' => (string) $v->tax,
            'phone' => (string) $v->phone,
            'email' => (string) $v->email,
            'address' => (string) $v->address,
            'latitude' => (string) ($v->latitude ?? 0),
            'longitude' => (string) ($v->longitude ?? 0),
            'comission' => $v->commission,
            'min_order' => $v->min_order,
            'max_order' => $v->max_order,
            'pickup' => (int) $v->pickup,
            'delivery' => (int) $v->delivery,
            'rating' => (int) round((float) ($rating ?? 5)),
            'reviews_count' => (int) ($v->reviews_count ?? $v->reviews()->count()),
            'charge_per_km' => (int) $v->charge_per_km,
            'is_open' => $v->is_open,
            'is_active' => (int) $v->is_active,
            'logo' => self::image($v->logo),
            'feature_image' => self::image($v->feature_image),
            'can_rate' => false,
            'allow_schedule_order' => $v->allow_schedule_order,
            'has_sub_categories' => false,
            'prepare_time' => $v->prepare_time,
            'delivery_time' => $v->delivery_time,
            'has_subscription' => true,
            'use_subscription' => false,
            'document_requested' => false,
            'pending_document_approval' => false,
            'fees' => [],
            'slots' => $v->allow_schedule_order ? self::slots() : [],
        ] + self::dates($v);

        if ($full) {
            $v->loadMissing(['menus' => fn ($q) => $q->where('is_active', true), 'categories.children', 'packageTypePricings.packageType']);
            $data['menus'] = $v->menus->map(fn ($m) => self::menu($m))->values();
            $data['categories'] = $v->categories->map(fn ($c) => self::category($c, true))->values();
            $data['has_sub_categories'] = $v->categories->contains(fn ($c) => $c->children->isNotEmpty());
            $data['package_types_pricing'] = $v->packageTypePricings->map(fn ($p) => self::pricing($p))->values();
        }

        return $data;
    }

    /** Hourly slots for the coming week. */
    private static function slots(): array
    {
        return collect(range(0, 6))->map(function ($i) {
            $day = now()->addDays($i);
            $times = collect(range(9, 21))
                ->filter(fn ($h) => $i > 0 || $h > (int) $day->format('G') + 1)
                ->map(fn ($h) => sprintf('%02d:00:00', $h))->values()->all();

            return ['date' => $day->toDateString(), 'times' => $times];
        })->filter(fn ($d) => $d['times'] !== [])->values()->all();
    }

    public static function pricing(Models\PackageTypePricing $p): array
    {
        // Without one of these the store app can not even sign in.
        return $p->only(['id', 'vendor_id', 'package_type_id', 'max_booking_days', 'base_price', 'size_price', 'distance_price', 'field_required'])
            + ['price_per_kg' => (int) $p->price_per_kg, 'price_per_km' => (int) $p->price_per_km, 'is_active' => (int) $p->is_active, 'auto_assignment' => (int) $p->auto_assignment,
                'package_type' => self::packageType($p->packageType)] + self::dates($p);
    }

    public static function packageType(Models\PackageType $t): array
    {
        return [
            'id' => $t->id,
            'name' => $t->name,
            'description' => (string) $t->description,
            'is_active' => (int) $t->is_active,
            'photo' => self::image($t->photo),
            'package_type_pricings_count' => (int) ($t->pricings_count ?? $t->pricings()->count()),
        ] + self::dates($t);
    }

    public static function optionGroup(Models\OptionGroup $g, ?int $vendorId): array
    {
        return [
            'id' => $g->id,
            'name' => $g->name,
            'vendor_id' => $vendorId,
            'multiple' => (int) $g->multiple,
            'required' => (int) $g->required,
            'max_options' => $g->max_options,
            'is_active' => (int) $g->is_active,
            'photo' => self::image(null),
            'options' => $g->options->map(fn ($o) => [
                'id' => $o->id,
                'name' => $o->name,
                'description' => (string) $o->description,
                'price' => $o->price,
                'product_id' => $g->product_id,
                'service_id' => $g->service_id,
                'option_group_id' => $g->id,
                'photo' => self::image($o->photo),
            ])->values(),
        ];
    }

    public static function productQuery(Builder $q): Builder
    {
        $q->with(['vendor' => fn ($v) => self::vendorQuery($v->getQuery()), 'optionGroups' => fn ($g) => $g->where('is_active', true), 'optionGroups.options', 'tags'])
            ->withAvg('reviews', 'rating')->withCount('reviews');

        // The routes are public, so the signed-in customer comes from the token when there is one.
        if ($id = Auth::guard('sanctum')->id()) {
            $q->withExists(['favourites as is_favourite' => fn ($f) => $f->where('user_id', $id)]);
        }

        return $q;
    }

    public static function product(Models\Product $p, bool $forVendor = false): array
    {
        $photos = collect($p->photos ?? [])->map(fn ($x) => self::image($x))->values();
        $data = [
            'id' => $p->id,
            'name' => $p->name,
            'barcode' => (string) $p->barcode,
            'description' => (string) $p->description,
            'price' => $p->price,
            'discount_price' => $p->discount_price ?? 0,
            'capacity' => $p->capacity,
            'unit' => $p->unit,
            'package_count' => $p->package_count,
            'featured' => (int) $p->featured,
            'plus_option' => (int) $p->plus_option,
            'is_favourite' => (bool) ($p->is_favourite ?? false),
            'deliverable' => (int) $p->deliverable,
            'digital' => (int) $p->digital,
            'is_active' => (int) $p->is_active,
            'vendor_id' => $p->vendor_id,
            'category_id' => $p->category_id,
            'photo' => $photos->first() ?? self::image(null),
            'photos' => $photos->isEmpty() ? [self::image(null)] : $photos,
            'available_qty' => $p->available_qty,
            'rating' => round((float) ($p->reviews_avg_rating ?? 0), 1),
            'reviews_count' => (int) ($p->reviews_count ?? 0),
            'age_restricted' => $p->age_restricted,
            'vendor' => self::vendor($p->vendor),
            'option_groups' => $p->optionGroups->map(fn ($g) => self::optionGroup($g, $p->vendor_id))->values(),
            'tags' => $p->tags->map(fn ($t) => self::tag($t))->values(),
        ] + self::dates($p);

        if ($forVendor) {
            $data['menus'] = $p->menus->map(fn ($m) => self::menu($m))->values();
            $data['categories'] = $p->category ? [self::category($p->category)] : [];
            $data['sub_categories'] = $p->subcategory ? [self::category($p->subcategory)] : [];
        }

        return $data;
    }

    public static function tag(Models\Tag $t): array
    {
        return ['id' => $t->id, 'name' => $t->name, 'in_order' => $t->in_order];
    }

    public static function serviceQuery(Builder $q): Builder
    {
        return $q->with(['vendor' => fn ($v) => self::vendorQuery($v->getQuery()), 'category', 'optionGroups.options']);
    }

    public static function service(Models\Service $s): array
    {
        $photos = collect($s->photos ?? [])->map(fn ($x) => self::image($x))->values();

        return [
            'id' => $s->id,
            'name' => $s->name,
            'description' => (string) $s->description,
            'price' => $s->price,
            'discount_price' => $s->discount_price ?? 0,
            'duration' => $s->duration,
            'is_active' => (int) $s->is_active,
            'vendor_id' => $s->vendor_id,
            'category_id' => $s->category_id,
            'subcategory_id' => $s->subcategory_id,
            'vendor' => self::vendor($s->vendor),
            'category' => $s->category ? self::category($s->category) : null,
            'photos' => $photos->isEmpty() ? [self::image(null)] : $photos,
            'location' => $s->location,
            'age_restricted' => $s->age_restricted,
            'option_groups' => $s->optionGroups->where('is_active', true)->map(fn ($g) => self::optionGroup($g, $s->vendor_id))->values(),
        ] + self::dates($s);
    }

    public static function banner(Models\Banner $b): array
    {
        return [
            'id' => $b->id,
            'name' => $b->name,
            'link' => $b->link,
            'photo' => self::image($b->photo),
            'category' => $b->category ? self::category($b->category->loadMissing('vendorType')) : null,
            'vendor' => $b->vendor ? self::vendor($b->vendor) : null,
        ];
    }

    public static function coupon(Models\Coupon $c, ?Models\User $user): array
    {
        return [
            'id' => $c->id,
            'vendor_type_id' => $c->vendor_type_id,
            'code' => $c->code,
            'description' => (string) $c->description,
            'color' => $c->color,
            'photo' => self::image($c->photo),
            'discount' => $c->discount,
            'min_order_amount' => $c->min_order_amount,
            'max_coupon_amount' => $c->max_coupon_amount,
            'percentage' => (int) $c->percentage,
            'expires_on' => $c->expires_on->toDateString(),
            'formatted_expires_on' => $c->expires_on->format('d M Y'),
            'times' => $c->times,
            'use_left' => $c->usesLeft($user),
            'expired' => $c->isExpired(),
            'is_active' => (int) $c->is_active,
            'for_delivery' => $c->for_delivery,
            'products' => [],
            'vendors' => $c->vendor ? [self::vendor($c->vendor)] : [],
        ];
    }

    public static function paymentMethod(Models\PaymentMethod $m): array
    {
        return [
            'id' => $m->id,
            'name' => $m->name,
            'slug' => $m->slug,
            'instruction' => (string) $m->instruction,
            'is_active' => (int) $m->is_active,
            'is_cash' => (int) $m->is_cash,
            'photo' => self::image($m->photo),
        ] + self::dates($m);
    }

    public static function address(Models\DeliveryAddress $a, ?bool $canDeliver = null): array
    {
        return [
            'id' => $a->id,
            'user_id' => $a->user_id,
            'name' => $a->name,
            'description' => (string) $a->description,
            'address' => $a->address,
            'city' => (string) $a->city,
            'state' => (string) $a->state,
            'country' => (string) $a->country,
            'latitude' => $a->latitude,
            'longitude' => $a->longitude,
            'is_default' => (int) $a->is_default,
            'can_deliver' => $canDeliver,
            'photo' => self::image(null),
        ] + self::dates($a);
    }

    public static function vehicleType(Models\VehicleType $t): array
    {
        return [
            'id' => $t->id,
            'name' => $t->name,
            'slug' => $t->slug,
            'base_fare' => $t->base_fare,
            'distance_fare' => $t->distance_fare,
            'time_fare' => $t->time_fare,
            'min_fare' => $t->min_fare,
            'total' => $t->min_fare,
            'is_active' => (int) $t->is_active,
            'photo' => self::image($t->photo),
            'currency' => self::currency(),
        ] + self::dates($t);
    }

    public static function vehicle(Models\Vehicle $v): array
    {
        $v->loadMissing(['carModel.carMake', 'vehicleType']);

        return [
            'id' => $v->id,
            'driver_id' => $v->driver_id,
            'car_model_id' => $v->car_model_id,
            'vehicle_type_id' => $v->vehicle_type_id,
            'reg_no' => $v->reg_no,
            'color' => $v->color,
            'photo' => self::image($v->photo),
            'is_active' => (int) $v->is_active,
            'verified' => $v->verified,
            'car_model' => [
                'id' => $v->carModel->id,
                'name' => $v->carModel->name,
                'car_make_id' => $v->carModel->car_make_id,
                'car_make' => ['id' => $v->carModel->carMake->id, 'name' => $v->carModel->carMake->name],
            ],
            'vehicle_type' => self::vehicleType($v->vehicleType),
        ];
    }

    public const ORDER_WITH = [
        'user.wallet', 'driver.activeVehicle', 'vendor.vendorType', 'statuses', 'deliveryAddress', 'paymentMethod', 'packageType',
        'products.product.vendor.vendorType', 'products.product.optionGroups.options', 'products.product.tags',
        'orderService.service.vendor.vendorType', 'orderService.service.category', 'orderService.service.optionGroups.options',
        'stops.deliveryAddress', 'taxiOrder', 'reviews',
    ];

    public static function order(Models\Order $o, ?Models\User $viewer): array
    {
        $done = $o->status === 'delivered';
        $mine = $viewer && $viewer->id === $o->user_id;
        $reviewed = $mine && $done ? Models\ProductReview::where('order_id', $o->id)->pluck('product_id')->all() : [];
        $files = fn (?array $list) => collect($list ?? [])->map(fn ($f) => ['link' => self::image($f['path']), 'collection_name' => $f['type'] ?? 'default'])->values();
        $stops = $o->stops->map(fn ($s) => [
            'id' => $s->id,
            'order_id' => $o->id,
            'stop_id' => $s->delivery_address_id,
            'name' => (string) $s->name,
            'phone' => (string) $s->phone,
            'note' => (string) $s->note,
            'verified' => (int) $s->verified,
            'delivery_address' => $s->deliveryAddress ? self::address($s->deliveryAddress) : null,
            'attachments' => $files($s->attachments),
        ] + self::dates($s))->values();
        $last = $o->stops->last();

        return [
            'id' => $o->id,
            'code' => $o->code,
            // Only the customer holds the hand-over code; the driver has to ask for it.
            'verification_code' => $viewer && ($mine || $viewer->role === 'driver') ? $o->verification_code : '',
            'type' => $o->type,
            'status' => $o->status,
            'payment_status' => $o->payment_status,
            'can_rate' => $mine && $done && $o->vendor_id && ! $o->reviews->whereNotNull('vendor_id')->count(),
            'can_rate_driver' => $mine && $done && $o->driver_id && ! $o->reviews->whereNotNull('driver_id')->count(),
            'can_cancel' => $mine && self::cancellable($o),
            'note' => $o->note ?? '--',
            'photo' => $o->photo ? self::image($o->photo) : null,
            'attachments' => $files($o->attachments),
            'sub_total' => $o->sub_total,
            'discount' => $o->discount,
            'delivery_fee' => $o->delivery_fee,
            'comission' => $o->commission,
            'tax' => $o->tax,
            'tax_rate' => $o->tax_rate,
            'tip' => $o->tip,
            'total' => $o->total,
            'fees' => [],
            'user_id' => $o->user_id,
            'vendor_id' => $o->vendor_id,
            'driver_id' => $o->driver_id,
            'delivery_address_id' => $o->delivery_address_id,
            'payment_method_id' => $o->payment_method_id,
            'payment_link' => '',
            'pickup_date' => $o->pickup_date,
            'pickup_time' => $o->pickup_time,
            'weight' => $o->weight,
            'length' => $o->length,
            'height' => $o->height,
            'width' => $o->width,
            'payer' => (int) $o->payer,
            'recipient_name' => $last?->name,
            'recipient_phone' => $last?->phone,
            'user' => self::publicUser($o->user),
            'driver' => $o->driver ? self::publicUser($o->driver) + ['vehicle' => $o->driver->activeVehicle ? self::vehicle($o->driver->activeVehicle) : null] : null,
            'vendor' => $o->vendor ? self::vendor($o->vendor) : null,
            'delivery_address' => $o->deliveryAddress ? self::address($o->deliveryAddress) : null,
            'pickup_location' => $stops->first()['delivery_address'] ?? null,
            'dropoff_location' => $stops->last()['delivery_address'] ?? null,
            'payment_method' => $o->paymentMethod ? self::paymentMethod($o->paymentMethod) : null,
            'package_type' => $o->packageType ? self::packageType($o->packageType) : null,
            'stops' => $stops,
            'statuses' => $o->statuses->map(fn ($s) => ['id' => $s->id, 'name' => $s->name, 'reason' => $s->reason, 'model_type' => 'order', 'model_id' => $o->id] + self::dates($s))->values(),
            'products' => $o->products->map(fn ($p) => [
                'id' => $p->id,
                'order_id' => $o->id,
                'product_id' => $p->product_id,
                'quantity' => $p->quantity,
                'price' => $p->price,
                'options' => $p->options,
                'reviewed' => ! $mine || ! $done || in_array($p->product_id, $reviewed),
                'product' => $p->product ? self::product($p->product) : null,
            ] + self::dates($p))->values(),
            'order_service' => $o->orderService ? [
                'id' => $o->orderService->id,
                'order_id' => $o->id,
                'service_id' => $o->orderService->service_id,
                'hours' => $o->orderService->hours,
                'price' => $o->orderService->price,
                'options' => (string) $o->orderService->options,
                'service' => self::service($o->orderService->service),
            ] : null,
            'taxi_order' => $o->taxiOrder ? self::taxi($o->taxiOrder) : null,
        ] + self::dates($o);
    }

    public static function cancellable(Models\Order $o): bool
    {
        return in_array($o->status, $o->isTaxi() ? ['pending', 'scheduled', 'preparing', 'ready'] : ['pending', 'scheduled'], true);
    }

    private static function taxi(Models\TaxiOrder $t): array
    {
        return [
            'id' => $t->id,
            'order_id' => $t->order_id,
            'vehicle_type_id' => $t->vehicle_type_id,
            'pickup_latitude' => (string) $t->pickup_latitude,
            'pickup_longitude' => (string) $t->pickup_longitude,
            'pickup_address' => $t->pickup_address,
            'dropoff_latitude' => (string) $t->dropoff_latitude,
            'dropoff_longitude' => (string) $t->dropoff_longitude,
            'dropoff_address' => $t->dropoff_address,
            'base_fare' => (string) $t->base_fare,
            'distance_fare' => (string) $t->distance_fare,
            'time_fare' => (string) $t->time_fare,
            'trip_distance' => (string) $t->trip_distance,
            'trip_time' => (string) $t->trip_time,
            'currency' => self::currency(),
        ] + self::dates($t);
    }
}
