<?php

namespace Database\Seeders;

use App\Models;
use App\Models\User;
use App\Services\HubDesk;
use App\Services\WalletService;
use Illuminate\Database\Seeder;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;

/**
 * Fills every app with more sample shops, items, posts and bookings, so that nothing looks empty.
 * Runs once on top of the other demo seeders (deploy/deploy.php remembers that); it only adds, and rewrites
 * a sample text or picture only while it is still exactly as the first seeders left it.
 */
class FillSeeder extends Seeder
{
    /** Sample people who write posts and reviews. Nobody knows their passwords. */
    private const PEOPLE = [
        ['Ayesha Malik', 'l-16'], ['Bilal Ahmed', 'l-17'], ['Sara Iqbal', 'l-15'], ['Usman Tariq', 'l-18'], ['Hina Raza', 'c-roses'], ['Omar Farooq', 'v-mountain'],
        ['Zainab Noor', 'v-flower'], ['Hamza Sheikh', 'r-moto'], ['Maryam Khan', 'v-cat'], ['Daniyal Butt', 'w-2'], ['Nida Aslam', 'v-sunset'], ['Kamran Ali', 'v-boat'],
    ];

    private const PRAISE = [
        5 => ['Exactly as in the picture. Will order again.', 'Quick, friendly and very good quality.', 'Better than I expected!', 'Everything was perfect, thank you.', 'My family loved it.'],
        4 => ['Good value for the price.', 'Nice, only the wait was a little long.', 'Very good, I will come back.', 'Well done, one small thing was missing.'],
        3 => ['It was okay, nothing special.', 'Fine, but I have had better.'],
    ];

    /** Nobody should take these for the opinion of a real customer. */
    private const SAMPLE = ' (sample review)';

    /** @var array<int, User> */
    protected array $people = [];

    private int $n = 0;

    /** Posts get newer one by one, as if people had written them over the last days. */
    private int $minutes = 60 * 48;

    public function run(): void
    {
        $customer = User::where('email', 'customer@superapp.test')->first();
        if (! config('demo.enabled') || ! $customer || User::where('email', 'ayesha.malik@people.superapp.test')->exists()) {
            return;
        }
        File::ensureDirectoryExists(storage_path('app/public/demo'));
        File::copyDirectory(database_path('seeders/art'), storage_path('app/public/demo'));

        DB::transaction(function () use ($customer) {
            foreach (self::PEOPLE as $i => [$name, $art]) {
                $this->people[] = User::create(['name' => $name, 'email' => Str::slug($name, '.').'@people.superapp.test', 'phone' => '+9230000006'.str_pad((string) $i, 2, '0', STR_PAD_LEFT),
                    'role' => 'client', 'password' => Str::random(40), 'country_code' => 'PK', 'photo' => 'demo/'.Art::name($art)]);
            }
            $this->shops();
            $this->orders($customer);
            $this->hub();
            $this->personal($customer);
            $this->hubOrders($customer);
            $this->media();
            $this->social();
            $this->experts($customer);
            $this->rides();
            $this->fitness();
            $this->giving($customer);
            $this->interior();
            $this->betting();
        });
    }

    private function photo(string $art): string
    {
        return 'demo/'.Art::name($art);
    }

    /** A copy in the folder an app reads its pictures from. */
    private function put(string $art, string $folder): string
    {
        Storage::disk('public')->put($path = "{$folder}/".Art::name($art), Art::read($art));

        return $path;
    }

    /** The same "random" choice every time. */
    protected function pick(array $list): mixed
    {
        return $list[crc32('fill'.$this->n++) % count($list)];
    }

    /** @return array{User, int, string} */
    private function opinion(): array
    {
        $stars = $this->pick([5, 5, 5, 4, 4, 5, 4, 3]);

        return [$this->pick($this->people), $stars, $this->pick(self::PRAISE[$stars]).self::SAMPLE];
    }

    private function type(string $slug): ?Models\VendorType
    {
        return Models\VendorType::where('slug', $slug)->first();
    }

    // ---- shops ----

    private function shops(): void
    {
        $old = [
            'Cotton Shirt' => 'Breathable cotton with a button-down collar.', 'Running Shoes' => 'Light sole and soft lining for daily runs.', 'Classic Watch' => 'Steel case, leather strap and a date window.',
            'Headphones' => 'Closed ear cups and 30 hours of music.', 'Smart Phone' => 'Bright screen, two cameras and all-day battery.', 'Desk Lamp' => 'Warm light with three brightness steps.',
            'Beef Burger' => 'Flame-grilled beef, cheddar, lettuce and our own sauce.', 'Chicken Burger' => 'Crispy chicken fillet with slaw and mayo.', 'Margherita Pizza' => 'Tomato, mozzarella and fresh basil.',
            'Tikka Pizza' => 'Spicy chicken tikka, onion and green pepper.', 'Fresh Coffee' => 'Freshly ground, served hot.', 'Ice Cream Cup' => 'Two scoops of your choice.',
            'Fresh Apples 1 kg' => 'Crisp red apples from the hills.', 'Brown Bread' => 'Whole wheat, baked this morning.', 'Eggs, 12 pack' => 'Free-range eggs from a farm nearby.', 'Basmati Rice 5 kg' => 'Long, aromatic grains, aged for a year.',
            'Mineral Water 6 x 1.5 L' => 'Still water with a balanced taste.', 'Vitamin C Tablets' => 'One tablet a day with water.', 'Honey Cough Syrup' => 'Soothes a dry throat. For ages 6 and up.', 'Face Masks, 50 pack' => 'Three layers and soft ear loops.',
            'Hand Soap' => 'Mild soap with olive oil.', 'Double Room' => 'Double bed, bathroom and a view of the garden.', 'Family Suite' => 'Two bedrooms and a sitting room for up to five.', 'Event Hall' => 'For parties and meetings up to 150 guests.',
            'Home Cleaning' => 'Kitchen, bathroom, floors and dusting.', 'Plumber Visit' => 'Taps, leaks and drains. Parts are extra.', 'Electrician Visit' => 'Sockets, fans, lights and fuses.', 'Haircut at Home' => 'Cut and styling in your living room.',
        ];
        foreach ([Models\Product::class, Models\Service::class] as $model) {
            foreach ($model::with('vendor')->whereIn('name', array_keys($old))->get() as $x) {
                if ($x->description === "<p>{$x->name} from {$x->vendor->name}.</p>") {
                    $x->update(['description' => "<p>{$old[$x->name]}</p>"]);
                }
            }
        }

        $at = 0;
        foreach (require __DIR__.'/data/shops.php' as $slug => $shops) {
            if (! $type = $this->type($slug)) {
                continue;
            }
            foreach ($shops as [$name, $logo, $cover, $address, $about, $cats]) {
                $at++;
                if ($name === null) {
                    // The first shop of this app: it may have been removed since.
                    if (! $v = Models\Vendor::where('email', "shop.{$slug}@superapp.test")->first()) {
                        continue;
                    }
                    if ($v->description === "{$v->name}, demo shop") {
                        $v->update(['description' => $about]);
                    }
                } else {
                    [$lat, $lng] = match (true) {
                        str_contains($address, 'Karachi') => [24.8138, 67.03], str_contains($address, 'Islamabad') => [33.7104, 73.0561], str_contains($address, 'Abbottabad') => [34.0729, 73.3812], default => [31.5204, 74.3587]
                    };
                    $v = Models\Vendor::create([
                        'vendor_type_id' => $type->id, 'name' => $name, 'description' => $about, 'phone' => '+92420000001'.str_pad((string) $at, 2, '0', STR_PAD_LEFT), 'email' => Str::slug($name).'@shops.superapp.test', 'address' => $address,
                        'latitude' => $lat + sin($at * 2.4) * .03, 'longitude' => $lng + cos($at * 2.4) * .03, 'logo' => $this->photo($logo), 'feature_image' => $this->photo($cover),
                        'base_delivery_fee' => 1, 'delivery_fee' => 0.4, 'charge_per_km' => true, 'delivery_range' => in_array($slug, ['booking', 'service'], true) ? 2000 : 50, 'tax' => 5, 'commission' => 10,
                        'allow_schedule_order' => in_array($slug, ['booking', 'service'], true), 'prepare_time' => $this->pick(['10-15', '15-20', '20-30']), 'delivery_time' => $this->pick(['20-30', '25-40', '30-45']), 'featured' => $at % 2 === 0, 'is_active' => true,
                    ]);
                }
                $this->shelves($slug, $type, $v, $cats);
                foreach (range(1, 4) as $_) {
                    $this->review($v);
                }
            }
        }

        // The sale and the slides at the top of each shop app.
        if ($sale = Models\FlashSale::where('name', 'Flash sale')->first()) {
            $sale->products()->syncWithoutDetaching(Models\Product::where('discount_price', '>', 0)->whereHas('vendor', fn ($v) => $v->where('vendor_type_id', $sale->vendor_type_id))->limit(14)->pluck('id'));
        }
        foreach ([
            ['Sushi night', 'f-sushi', 'food', 'Noodle Street'], ['Something sweet', 'f-donut', 'food', 'Sweet Tooth'], ['New season', 'c-dress', 'commerce', 'Style Studio'], ['Smart living', 'c-headph', 'commerce', 'Gadget World'],
            ['Straight from the farm', 'g-pepper', 'grocery', 'Fresh Valley Market'], ['Fill your cupboard', 'g-spice', 'grocery', 'Pantry Plus'], ['Care for your family', 'm-pills', 'pharmacy', 'City Medicos'], ['Glow with care', 'c-cream', 'pharmacy', 'Wellness Pharmacy'],
            ['By the sea', 'b-2', 'booking', 'Ocean Pearl Resort'], ['Into the hills', 'b-cabin', 'booking', 'Mountain Escape'], ['Shine again', 's-carwash', 'service', 'AutoCare Pro'], ['Learn at home', 's-tutor2', 'service', 'Expert Hub'],
        ] as $i => [$title, $art, $slug, $shop]) {
            if ($v = Models\Vendor::where('name', $shop)->first()) {
                Models\Banner::create(['name' => $title, 'photo' => $this->photo($art), 'vendor_type_id' => $v->vendor_type_id, 'vendor_id' => $v->id, 'sort' => 10 + $i, 'featured' => false]);
            }
        }
        foreach ([['FRESH5', '5 off a basket over 40', 5, false, 40, 'grocery', 'g-pepper'], ['HUNGRY15', '15% off your dinner', 15, true, 15, 'food', 'f-curry'], ['STYLE20', '20% off new clothes', 20, true, 50, 'commerce', 'c-jacket2']] as [$code, $text, $off, $percent, $min, $slug, $art]) {
            Models\Coupon::firstOrCreate(['code' => $code], ['description' => $text, 'discount' => $off, 'percentage' => $percent, 'min_order_amount' => $min, 'max_coupon_amount' => 25, 'times' => 5, 'expires_on' => now()->addYear(), 'photo' => $this->photo($art), 'color' => '#343434', 'vendor_type_id' => $this->type($slug)?->id]);
        }
    }

    private function shelves(string $slug, Models\VendorType $type, Models\Vendor $v, array $cats): void
    {
        foreach ($cats as $title => [$photo, $items]) {
            $c = Models\Category::firstOrCreate(['vendor_type_id' => $type->id, 'name' => $title, 'parent_id' => null], ['photo' => $this->photo($photo), 'color' => $type->color]);
            $v->categories()->syncWithoutDetaching([$c->id]);
            $menu = $slug === 'food' ? $v->menus()->firstOrCreate(['name' => $title], ['photo' => $this->photo($photo)]) : null;
            foreach ($items as $name => [$art, $price, $sale, $unit, $text]) {
                $data = ['vendor_id' => $v->id, 'category_id' => $c->id, 'name' => $name, 'price' => $price, 'discount_price' => $sale, 'description' => "<p>{$text}</p>", 'photos' => [$this->photo($art)]];
                if (in_array($slug, ['booking', 'service'], true)) {
                    Models\Service::create($data + ['duration' => $unit, 'location' => $slug === 'service']);

                    continue;
                }
                $p = Models\Product::create($data + ['available_qty' => 60 + crc32($name) % 90, 'featured' => $sale > 0, 'unit' => $unit]);
                $menu?->products()->attach($p);
                if (str_ends_with($unit, 'inch') && $slug === 'food') {
                    $p->optionGroups()->create(['name' => 'Size', 'required' => true])->options()->createMany([['name' => 'Medium', 'price' => 0], ['name' => 'Large', 'price' => 4]]);
                    $p->optionGroups()->create(['name' => 'Extras', 'multiple' => true])->options()->createMany([['name' => 'Extra cheese', 'price' => 1.5], ['name' => 'Olives', 'price' => 1]]);
                }
            }
        }
    }

    /** A finished order of one of the people, with what they thought of it. */
    private function review(Models\Vendor $v): void
    {
        [$who, $stars, $text] = $this->opinion();
        $asService = $v->services()->exists();
        $list = $asService ? $v->services : $v->products;
        if ($list->isEmpty()) {
            return;
        }
        $x = $list[crc32('item'.$this->n++) % $list->count()];
        $day = now()->subDays(2 + crc32('day'.$this->n++) % 60)->setTime(12 + $this->n % 9, 15);
        $order = $this->order($who, $v, [[$x, 1]], 'delivered', $day);
        $v->reviews()->create(['user_id' => $who->id, 'order_id' => $order->id, 'rating' => $stars, 'review' => $text])->forceFill(['created_at' => $day, 'updated_at' => $day])->saveQuietly();
        if (! $asService) {
            Models\ProductReview::create(['user_id' => $who->id, 'order_id' => $order->id, 'product_id' => $x->id, 'rating' => $stars, 'review' => $text]);
        }
    }

    /** Only the record: no money moves and nobody is told. */
    protected function order(User $u, Models\Vendor $v, array $lines, string $status, Carbon $at, ?int $driver = null): Models\Order
    {
        $price = fn ($x) => $x->discount_price > 0 ? $x->discount_price : $x->price;
        $lines = $lines[0][0] instanceof Models\Service ? [$lines[0]] : $lines;
        $sub = round(array_sum(array_map(fn ($l) => $price($l[0]) * $l[1], $lines)), 2);
        $asService = $lines[0][0] instanceof Models\Service;
        $fee = $asService ? 0 : 2;
        $tax = round($sub * $v->tax / 100, 2);
        $slug = $v->vendorType->slug;
        $order = Models\Order::create([
            'code' => Str::upper(Str::random(10)), 'verification_code' => (string) random_int(1000, 9999), 'type' => $slug, 'status' => $status, 'payment_status' => $status === 'delivered' ? 'successful' : 'pending',
            'user_id' => $u->id, 'vendor_id' => $v->id, 'driver_id' => $driver, 'delivery_address_id' => $asService ? null : Models\DeliveryAddress::where('user_id', $u->id)->value('id'), 'payment_method_id' => Models\PaymentMethod::where('is_cash', true)->value('id'),
            'sub_total' => $sub, 'delivery_fee' => $fee, 'tax' => $tax, 'tax_rate' => $v->tax, 'total' => $sub + $fee + $tax, 'pickup_date' => $asService ? $at->copy()->addDay()->toDateString() : null, 'pickup_time' => $asService ? '11:00' : null,
        ]);
        foreach ($lines as [$x, $qty]) {
            $asService
                ? $order->orderService()->create(['service_id' => $x->id, 'hours' => $qty, 'price' => $price($x)])
                : $order->products()->create(['product_id' => $x->id, 'quantity' => $qty, 'price' => $price($x)]);
        }
        foreach (match ($status) {
            'delivered' => ['pending', 'preparing', 'enroute', 'delivered'], 'enroute' => ['pending', 'preparing', 'enroute'], 'preparing' => ['pending', 'preparing'], default => ['pending']
        } as $i => $s) {
            $order->statuses()->create(['name' => $s])->forceFill(['created_at' => $at->copy()->addMinutes($i * 12)])->saveQuietly();
        }
        $order->forceFill(['created_at' => $at, 'updated_at' => $at])->saveQuietly();

        return $order;
    }

    /** What the test customer has ordered, and what waits for the test shops. */
    private function orders(User $customer): void
    {
        foreach ([['Home', 'Gulberg III, Lahore', 31.5167, 74.3520], ['Office', 'Liberty Market, Lahore', 31.5102, 74.3441]] as $i => [$name, $address, $lat, $lng]) {
            Models\DeliveryAddress::firstOrCreate(['user_id' => $customer->id, 'name' => $name], ['address' => $address, 'city' => 'Lahore', 'state' => 'Punjab', 'country' => 'Pakistan', 'latitude' => $lat, 'longitude' => $lng, 'is_default' => $i === 0 && ! Models\DeliveryAddress::where('user_id', $customer->id)->exists()]);
        }
        foreach (['food', 'commerce', 'grocery', 'pharmacy', 'booking', 'service'] as $k => $slug) {
            $v = Models\Vendor::where('email', "shop.{$slug}@superapp.test")->first();
            $list = $v ? ($v->services()->exists() ? $v->services()->get() : $v->products()->get()) : collect();
            if ($list->count() < 4) {
                continue;
            }
            $this->order($customer, $v, [[$list[0], 2], [$list[3], 1]], 'delivered', now()->subDays(9 + $k));
            $this->order($this->people[$k], $v, [[$list[1], 1], [$list[2], 2]], 'preparing', now()->subMinutes(35));
            $this->order($customer, $v, [[$list[2], 1]], 'pending', now()->subMinutes(12 + $k));
        }
        $courier = Models\Vendor::where('email', 'shop.parcel@superapp.test')->first();
        $places = Models\DeliveryAddress::where('user_id', $customer->id)->orderBy('id')->pluck('id');
        $boxes = Models\PackageType::orderBy('id')->pluck('id')->all();
        if ($courier && $boxes && $places->count() > 1) {
            foreach ([['pending', 0, '0.5', 6.5, 'Contract, please keep it flat', 'Sara Iqbal'], ['enroute', 1, '2', 9.2, 'Birthday present', 'Bilal Ahmed'], ['delivered', 6, '12', 18.4, 'Two chairs, ring the bell', 'Hina Raza'], ['delivered', 11, '1', 7.1, 'Books', 'Omar Farooq']] as $i => [$status, $ago, $kg, $fee, $note, $to]) {
                $day = now()->subDays($ago)->subHours(1);
                $done = $status === 'delivered';
                $o = Models\Order::create(['code' => Str::upper(Str::random(10)), 'verification_code' => (string) random_int(1000, 9999), 'type' => 'package', 'status' => $status, 'payment_status' => $done ? 'successful' : 'pending', 'user_id' => $customer->id, 'vendor_id' => $courier->id,
                    'payment_method_id' => Models\PaymentMethod::where('is_cash', true)->value('id'), 'package_type_id' => $boxes[$i % count($boxes)], 'weight' => $kg, 'note' => $note, 'delivery_fee' => $fee, 'total' => $fee]);
                foreach ([$places[0], $places[1]] as $k => $place) {
                    $o->stops()->create(['delivery_address_id' => $place, 'name' => $k ? $to : $customer->name, 'phone' => $k ? '+923000000600' : $customer->phone, 'note' => $k ? $note : null, 'verified' => $done]);
                }
                foreach (match ($status) {
                    'delivered' => ['pending', 'preparing', 'enroute', 'delivered'], 'enroute' => ['pending', 'preparing', 'enroute'], default => ['pending']
                } as $k => $name) {
                    $o->statuses()->create(['name' => $name])->forceFill(['created_at' => $day->copy()->addMinutes($k * 15)])->saveQuietly();
                }
                $o->forceFill(['created_at' => $day, 'updated_at' => $day])->saveQuietly();
            }
        }
        foreach (Models\Product::where('discount_price', '>', 0)->orderBy('id')->limit(40)->get()->nth(5) as $p) {
            Models\Favourite::firstOrCreate(['user_id' => $customer->id, 'product_id' => $p->id]);
        }
    }

    // ---- the 36 apps of data/hub.php ----

    private function hub(): void
    {
        $base = require __DIR__.'/data/hub.php';
        $seller = User::where('email', 'seller@superapp.test')->first();
        $n = 100;
        foreach (require __DIR__.'/data/more.php' as $slug => $groups) {
            if (! $app = $this->type($slug) ? Models\HubApp::where('vendor_type_id', $this->type($slug)->id)->first() : null) {
                continue;
            }
            $a = $base[$slug];
            foreach ($groups as $name => $rows) {
                $group = $app->groups()->firstOrCreate(['name' => $name], ['sort' => $app->groups()->count()]);
                foreach ($rows as $row) {
                    [$art, $title, $subtitle, $price] = $row;
                    $more = $row[4] ?? [];
                    $meta = $row[5] ?? [];
                    if (isset($a['hours'])) {
                        $meta += ['open' => $a['hours'][0], 'close' => $a['hours'][1], 'step' => $a['hours'][2]];
                    }
                    $starts = isset($more['starts']) ? now()->addDays($more['starts'][0])->setTime($more['starts'][1], 0) : null;
                    $ends = $starts ? $starts->copy()->addHours($more['hours']) : (isset($more['ends']) ? now()->addDays($more['ends'])->setTime(21, 0) : null);
                    $place = in_array($a['kind'], ['hourly', 'stay', 'property', 'classified'], true) ? ['lat' => 31.5204 + sin($n * 2.4) * .04, 'lng' => 74.3587 + cos($n * 2.4) * .04] : [];
                    $app->items()->create(array_diff_key($more, ['starts' => 1, 'ends' => 1, 'hours' => 1]) + $place + [
                        'hub_group_id' => $group->id, 'user_id' => ($a['seller'] ?? false) ? $seller?->id : null, 'title' => $title, 'subtitle' => $subtitle, 'description' => trim("{$subtitle}.\n{$a['text']}", " .\n").'.', 'price' => $price,
                        'photo' => $this->photo($art), 'meta' => $meta, 'starts_at' => $starts, 'ends_at' => $ends, 'sort' => $n++,
                    ]);
                }
            }
            // Dates of the first entries may have passed since they were made.
            $app->items()->whereNotNull('starts_at')->where('starts_at', '<', now()->addDay())->get()->each(fn ($i) => $i->update(['starts_at' => $i->starts_at->addDays(30), 'ends_at' => $i->ends_at?->addDays(30)]));
        }
        $kinds = ['cart', 'stay', 'hourly', 'slot', 'trip', 'course', 'deal'];
        foreach (Models\HubItem::whereHas('app', fn ($q) => $q->whereIn('kind', $kinds))->get() as $item) {
            foreach (range(1, 1 + $item->id % 3) as $_) {
                [$who, $stars, $text] = $this->opinion();
                Models\HubReview::firstOrCreate(['hub_item_id' => $item->id, 'user_id' => $who->id], ['stars' => $stars, 'text' => $text]);
            }
        }
    }

    /** Notes, tasks and the like of the test customer: these apps show only what belongs to the person who is signed in. */
    private function personal(User $u): void
    {
        $app = fn (string $slug) => Models\HubApp::whereHas('vendorType', fn ($t) => $t->where('slug', $slug))->first();
        $join = fn (Models\HubApp $a) => $a->members()->firstOrCreate(['user_id' => $u->id], ['name' => $u->name, 'phone' => $u->phone]);
        $keep = function (string $slug, string $type, array $rows) use ($app, $join, $u): void {
            if (! $a = $app($slug)) {
                return;
            }
            $join($a);
            foreach ($rows as $row) {
                $e = $a->entries()->create(['user_id' => $u->id, 'type' => $type, 'code' => Str::upper(Str::random(10))] + array_diff_key($row, ['ago' => 1]) + ['status' => 'pending']);
                $e->forceFill(['created_at' => $t = now()->subDays($row['ago'] ?? 0)->subHours(2), 'updated_at' => $t])->saveQuietly();
            }
        };
        $keep('tasks', 'task', [
            ['title' => 'Buy milk, eggs and bread', 'data' => ['list' => 'Shopping', 'priority' => 1], 'ends_at' => now()->addDay()->setTime(18, 0)],
            ['title' => 'Send the report to the team', 'data' => ['list' => 'Work', 'priority' => 2], 'ends_at' => now()->addDays(2)->setTime(12, 0)],
            ['title' => 'Call the plumber', 'data' => ['list' => 'Personal', 'priority' => 1]],
            ['title' => 'Book train tickets', 'data' => ['list' => 'Personal', 'priority' => 2], 'ends_at' => now()->addDays(5)->setTime(9, 0)],
            ['title' => 'Prepare Monday meeting', 'data' => ['list' => 'Work', 'priority' => 1], 'ends_at' => now()->addDays(4)->setTime(10, 0)],
            ['title' => 'Water the plants', 'data' => ['list' => 'Personal', 'priority' => 1], 'status' => 'done', 'ago' => 1],
        ]);
        $keep('notes', 'note', [
            ['title' => 'Trip to Hunza', 'data' => ['text' => "Warm jacket\nWalking shoes\nCamera and charger\nBook the guest house before Friday", 'color' => 2, 'pinned' => true]],
            ['title' => 'Karahi recipe', 'data' => ['text' => "1 kg chicken, 6 tomatoes, ginger, green chilli.\nHigh heat for 15 minutes, then ginger on top.", 'color' => 1, 'pinned' => false], 'ago' => 2],
            ['title' => 'Books to read', 'data' => ['text' => "The Time Machine\nTreasure Island\nPride and Prejudice", 'color' => 3, 'pinned' => false], 'ago' => 4],
            ['title' => 'Gift ideas', 'data' => ['text' => "Mum: scarf or flowers\nAli: football\nSara: headphones", 'color' => 4, 'pinned' => false], 'ago' => 6],
            ['title' => 'Meeting notes', 'data' => ['text' => "Launch in spring.\nDesign ready by the 15th.\nAsk for three quotes.", 'color' => 5, 'pinned' => false], 'ago' => 7],
        ]);
        $keep('health_records', 'record', [
            ['title' => 'Blood pressure', 'data' => ['kind' => 'pressure', 'value' => '118/76', 'note' => 'Morning']], ['title' => 'Blood pressure', 'data' => ['kind' => 'pressure', 'value' => '122/80', 'note' => 'After a walk'], 'ago' => 7],
            ['title' => 'Weight', 'data' => ['kind' => 'weight', 'value' => '72', 'note' => ''], 'ago' => 1], ['title' => 'Blood sugar', 'data' => ['kind' => 'sugar', 'value' => '94', 'note' => 'Fasting'], 'ago' => 3],
            ['title' => 'Vitamin D', 'data' => ['kind' => 'medicine', 'value' => '1 tablet', 'note' => 'With breakfast'], 'ago' => 5], ['title' => 'Peanuts', 'data' => ['kind' => 'allergy', 'value' => 'Mild', 'note' => 'Itchy skin'], 'ago' => 30],
        ]);
        $keep('wellness', 'mood', array_map(fn ($x, $i) => ['title' => $x[1], 'data' => ['score' => $x[0], 'note' => $x[2]], 'ago' => $i], [[4, 'Good', 'Slept well'], [5, 'Great', 'Dinner with friends'], [3, 'Okay', 'Long day'], [4, 'Good', 'Went for a run'], [2, 'Low', 'Headache'], [4, 'Good', ''], [5, 'Great', 'Finished a big task']], range(0, 6)));
        $keep('translator', 'phrase', [
            ['title' => 'Where is the station?', 'data' => ['text' => '¿Dónde está la estación?', 'from' => 'en', 'to' => 'es']], ['title' => 'Thank you very much', 'data' => ['text' => 'Çok teşekkür ederim', 'from' => 'en', 'to' => 'tr'], 'ago' => 1],
            ['title' => 'How much does it cost?', 'data' => ['text' => 'Combien ça coûte ?', 'from' => 'en', 'to' => 'fr'], 'ago' => 2], ['title' => 'Good morning', 'data' => ['text' => 'Guten Morgen', 'from' => 'en', 'to' => 'de'], 'ago' => 3],
        ]);
        $thing = fn ($name, $icon, $price, $w, $h, $x, $y) => compact('name', 'icon', 'price', 'w', 'h', 'x', 'y');
        $keep('interior_planner', 'room', [
            ['title' => 'Living room', 'data' => ['w' => 480, 'h' => 380, 'things' => [$thing('Sofa', 'weekend', 420, 210, 90, 135, 280), $thing('Coffee table', 'table_restaurant', 90, 110, 60, 185, 190), $thing('TV bench', 'tv', 140, 160, 40, 160, 10), $thing('Armchair', 'chair', 160, 80, 80, 20, 160), $thing('Plant', 'yard', 25, 40, 40, 430, 10)]]],
            ['title' => 'Bedroom', 'data' => ['w' => 400, 'h' => 350, 'things' => [$thing('Double bed', 'bed', 350, 180, 200, 110, 10), $thing('Wardrobe', 'door_sliding', 300, 200, 60, 100, 285), $thing('Desk', 'desk', 120, 120, 60, 10, 220)]], 'ago' => 3],
        ]);

        // Files, with the bytes really there.
        $files = [];
        foreach ([['Family trip', 'v-lake', 'Photos'], ['Our cat', 'v-cat', 'Photos'], ['New sofa', 't-sofa', 'Photos'], ['Favourite recipes', 'book-cooking', 'Documents'], ['Reading list', 'book-stories', 'Documents']] as $i => [$name, $art, $folder]) {
            $ext = str_starts_with($art, 'book') ? 'pdf' : 'jpg';
            $bytes = file_get_contents(database_path("seeders/art/{$art}.{$ext}"));
            Storage::disk('local')->put($path = 'hub/'.Str::random(40).".{$ext}", $bytes);
            $files[] = ['title' => "{$name}.{$ext}", 'file' => $path, 'file_size' => strlen($bytes), 'data' => ['name' => "{$name}.{$ext}", 'mime' => $ext === 'pdf' ? 'application/pdf' : 'image/jpeg', 'folder' => $folder], 'ago' => $i];
        }
        $keep('cloud_storage', 'file', $files);

        // Savings: the money comes from the wallet like in the app.
        if ($a = $app('digital_wallet')) {
            $join($a);
            app(WalletService::class)->credit($u, 600, 'Demo balance');
            foreach ([['New laptop', 900, 320], ['Holiday', 500, 180], ['Emergency fund', 1000, 100]] as [$title, $target, $saved]) {
                $e = $a->entries()->create(['user_id' => $u->id, 'type' => 'goal', 'code' => Str::upper(Str::random(10)), 'title' => $title, 'data' => ['target' => $target], 'status' => 'pending']);
                app(HubDesk::class)->goal($e, $saved, false);
            }
        }
        if ($a = $app('money_transfer')) {
            $join($a);
        }
        if ($a = $app('chat')) {
            $join($a);
            foreach ([
                [0, ['Hi! Are you coming on Saturday?', '>Yes, around seven.', 'Great, bring your camera!']], [1, ['The parcel arrived, thank you.', '>Good to hear. Is everything fine?', 'Perfect, all of it.']],
                [2, ['>Do you have the recipe from yesterday?', 'Sure, I will send it tonight.']], [5, ['Football tomorrow at six?', '>I am in.', 'See you at gate 4.']],
            ] as $k => [$who, $lines]) {
                foreach ($lines as $i => $text) {
                    $mine = $text[0] === '>';
                    $p = $this->people[$who];
                    $m = Models\HubMessage::create(['hub_app_id' => $a->id, 'from_id' => $mine ? $u->id : $p->id, 'to_id' => $mine ? $p->id : $u->id, 'body' => ltrim($text, '>'), 'read_at' => $k > 1 || $i < count($lines) - 1 ? now() : null]);
                    $m->forceFill(['created_at' => now()->subHours(4 * ($k + 1))->addMinutes($i * 3)])->saveQuietly();
                }
            }
        }
        if ($a = $app('video_call')) {
            $join($a);
            foreach ([[0, true, 'ended', 312, 1], [4, false, 'missed', 0, 2], [1, true, 'ended', 95, 3], [2, false, 'ended', 640, 5], [7, true, 'declined', 0, 8]] as [$who, $out, $status, $seconds, $ago]) {
                $at = now()->subDays($ago)->setTime(19, 10);
                $c = Models\HubCall::create(['caller_id' => $out ? $u->id : $this->people[$who]->id, 'callee_id' => $out ? $this->people[$who]->id : $u->id, 'video' => $who % 2 === 0, 'offer' => '', 'status' => $status,
                    'answered_at' => $seconds ? $at : null, 'ended_at' => $at->copy()->addSeconds($seconds ?: 20)]);
                $c->forceFill(['created_at' => $at])->saveQuietly();
            }
        }
        if ($a = $app('gaming')) {
            foreach ($a->items as $g) {
                foreach (array_slice($this->people, 0, 6) as $i => $p) {
                    $top = ['2048' => 4200, 'memory' => 900, 'snake' => 38, 'tap' => 96, 'tictactoe' => 7][$g->meta['engine'] ?? ''] ?? 100;
                    $a->entries()->firstOrCreate(['user_id' => $p->id, 'type' => 'score', 'hub_item_id' => $g->id], ['code' => Str::upper(Str::random(10)), 'title' => $g->title, 'amount' => (int) round($top * (1 - $i * .13)), 'data' => []]);
                }
            }
        }
    }

    /** Orders of the test customer in the 36 apps, placed the way the app does it, so stock, seats and wallet stay right. */
    private function hubOrders(User $u): void
    {
        $desk = app(HubDesk::class);
        app(WalletService::class)->credit($u, 700, 'Demo balance');
        $home = '12 Canal View, Lahore';
        $day = fn (int $n) => now()->addDays($n)->format('Y-m-d');
        $orders = ['cart', 'deal', 'auction', 'classified', 'courier', 'stay', 'hourly', 'slot', 'property', 'trip', 'event', 'job', 'course', 'bill', 'transfer'];
        foreach (Models\HubApp::whereIn('kind', $orders)->with('vendorType')->get() as $app) {
            $kind = ['property' => 'slot', 'event' => 'trip'][$app->kind] ?? $app->kind;
            // Cheap ones first: the test wallet is small.
            $items = $app->items()->where('is_active', true)->where('status', 'open')->where(fn ($q) => $q->whereNull('user_id')->orWhere('user_id', '!=', $u->id))
                ->orderBy('price')->orderBy('id')->get()->reject(fn ($i) => ($i->meta['rx'] ?? 'no') === 'yes' || $i->stock === 0 || ($i->ends_at ?? $i->starts_at)?->isPast())->values();
            $asks = [];
            if ($kind === 'cart') {
                foreach ($items->groupBy('user_id')->first()?->skip(3)->chunk(3)->take(3) ?? [] as $k => $few) {
                    $asks[] = ['address' => $home, 'pay' => 'cash', 'date' => $day($k + 1), 'time' => '17:00', 'lines' => $few->values()->map(fn ($i, $n) => ['item_id' => $i->id, 'qty' => 2 - $n % 2,
                        'options' => collect($app->rule('options', []))->mapWithKeys(fn ($o) => [$o => trim(explode(',', $i->meta[$o] ?? '')[0])])->filter()->all()])->all()];
                }
            } elseif ($kind === 'transfer') {
                foreach ([[0, 25, 'Lunch'], [3, 40, 'Cinema tickets'], [5, 15, 'Thank you!']] as [$who, $amount, $note]) {
                    $asks[] = ['to' => $this->people[$who]->email, 'amount' => $amount, 'note' => $note, 'password' => (string) config('demo.password')];
                }
            } else {
                foreach ($items->take(3) as $k => $i) {
                    $asks[] = ['item_id' => $i->id] + match ($kind) {
                        'auction' => ['amount' => ($i->entries()->where('status', 'pending')->max('amount') ?? $i->price) + (float) ($i->meta['step'] ?? 1)],
                        'classified' => ['amount' => round($i->price * .9), 'note' => 'Is it still available? I can pick it up today.'],
                        'courier' => ['weight' => 1 + $k, 'from_lat' => 31.5204, 'from_lng' => 74.3587, 'to_lat' => 31.47 + $k / 50, 'to_lng' => 74.41, 'receiver' => $this->people[$k]->name, 'phone' => $this->people[$k]->phone, 'from' => $home, 'to' => ['7 Model Town, Lahore', '31 Johar Town, Lahore', '4 DHA Phase 5, Lahore'][$k], 'contents' => ['Documents', 'Birthday gift', 'Books'][$k], 'pay' => 'cash'],
                        'stay' => ['date' => $day(5 + $k * 9), 'end' => $day(7 + $k * 9), 'guests' => 1, 'pay' => 'cash'],
                        'hourly' => ['date' => $day(1 + $k), 'time' => '10:00', 'hours' => 1 + $k, 'reference' => 'LEA-1234'],
                        'slot' => ['date' => $d = $day(2 + $k), 'time' => $desk->slots($i, $d)[1 + $k]['time'] ?? '10:00', 'name' => $u->name, 'address' => $home, 'pay' => 'cash'],
                        'trip' => ['date' => $day(6 + $k), 'people' => [$u->name]] + ($app->rule('seat_map') ? ['seats' => ['3A']] : []),
                        'job' => ['note' => 'I have three years of experience and can start next month.', 'phone' => $u->phone ?: '+923000000000'],
                        'bill' => ['reference' => str_pad('', (int) ($i->meta['digits'] ?? 0) ?: 10, '4021587396'), 'amount' => [42.5, 18, 27][$k]],
                        default => [],
                    };
                }
            }
            foreach ($asks as $k => $ask) {
                try {
                    $e = $desk->place($app, $u, Request::create('/', 'POST', $ask));
                    // The oldest one is finished, the next is on its way and the last is new.
                    foreach ([['confirmed', 'active', 'done'], ['confirmed'], []][$k] as $to) {
                        if (in_array($kind, ['cart', 'courier', 'bill'], true)) {
                            $desk->advance($e, $to, true);
                        }
                    }
                    if ($k === 0 && in_array($kind, ['stay', 'slot', 'job'], true)) {
                        $desk->advance($e, 'confirmed', true);
                    }
                    $e->forceFill(['created_at' => now()->subDays([6, 2, 0][$k])->subHours(1 + $k)] + ($e->status === 'done' && $e->starts_at ? ['starts_at' => now()->subDays(5)->setTime(17, 0)] : []))->saveQuietly();
                } catch (HttpExceptionInterface|ValidationException $x) {
                    // Sold out in the meantime, for example: then there is one order less.
                    $this->command?->warn("{$app->vendorType->slug}: {$x->getMessage()}");
                }
            }
        }
    }

    // ---- films, books, music ----

    private function category(string $slug, string $name, string $art): ?int
    {
        $type = $this->type($slug)?->id;

        return $type ? Models\Category::firstOrCreate(['vendor_type_id' => $type, 'name' => $name, 'parent_id' => null], ['photo' => $this->photo($art)])->id : null;
    }

    private function media(): void
    {
        foreach (['Journey to the Moon' => 'Three friends build a rocket in a barn and find out how far courage can take them.', 'City at Night' => 'A taxi driver, a singer and a lost bag: one night that changes three lives.', 'The Big Picnic' => 'A family outing goes wonderfully wrong.'] as $name => $text) {
            Models\Movie::where(['name' => $name, 'details' => 'Demo film. Change it in the admin panel.'])->update(['details' => $text]);
        }
        $rooms = Models\CinemaRoom::pluck('id')->all() ?: [Models\CinemaRoom::create(['name' => 'Hall 1'])->id];
        foreach ([
            ['The Last Summit', 'Adventure', 'v-mountain', '1h 52m', 'Two climbers must trust each other on the way down.'], ['Desert Wind', 'Adventure', 'v-desert', '2h 10m', 'A map maker crosses the dunes to find a lost well.'],
            ['Deep Blue', 'Adventure', 'v-fish', '1h 36m', 'A diver follows a strange light under the sea.'], ['Midnight Lane', 'Thriller', 'v-street', '1h 44m', 'Every night at twelve the same stranger walks past.'],
            ['The Old Castle', 'Thriller', 'v-castle', '1h 58m', 'A restorer hears music behind a wall.'], ['Steel Heart', 'Action', 'v-robot', '2h 03m', 'The city has one guardian, and he needs a new battery.'],
            ['Fast Lane', 'Action', 'r-c6', '1h 49m', 'One race, one night, no second chance.'], ['Letters from Paris', 'Romance', 'v-paris', '1h 41m', 'She answers a letter that was sent forty years ago.'],
            ['Rain in London', 'Romance', 'v-london', '1h 38m', 'Two strangers share an umbrella for a week.'], ['Max and the Moon', 'Family', 'v-dog', '1h 25m', 'A small dog with a very big plan.'],
            ['Carnival!', 'Family', 'v-wheel', '1h 33m', 'The fair is in town and the magician has vanished.'],
        ] as $i => [$name, $kind, $art, $time, $text]) {
            Models\Movie::firstOrCreate(['name' => $name], ['category_id' => $this->category('ticket', $kind, $art), 'cinema_room_id' => $rooms[$i % count($rooms)], 'duration' => $time, 'details' => $text, 'image' => $this->put($art, 'movies')]);
        }

        // Classics in the public domain, whole books.
        foreach ([
            ['Alice\'s Adventures in Wonderland', 'Lewis Carroll', 'Children', 'alice', 'v-flower', 'A girl follows a white rabbit down a hole and into a world where nothing makes sense.'], ['The Wonderful Wizard of Oz', 'L. Frank Baum', 'Children', 'oz', 'h-farm', 'A storm carries Dorothy and her dog to a magic land.'],
            ['The Jungle Book', 'Rudyard Kipling', 'Children', 'jungle', 'v-waterfall', 'Mowgli grows up among wolves, a bear and a panther.'], ['Treasure Island', 'Robert Louis Stevenson', 'Adventure', 'treasure', 'v-ship', 'A map, a ship and a crew that cannot be trusted.'],
            ['The Time Machine', 'H. G. Wells', 'Adventure', 'time', 'v-stars', 'An inventor travels 800,000 years into the future.'], ['The Adventures of Sherlock Holmes', 'Arthur Conan Doyle', 'Mystery', 'sherlock', 'v-street', 'Twelve cases of the most famous detective of all.'],
            ['Frankenstein', 'Mary Shelley', 'Mystery', 'frank', 'v-castle', 'A young scientist creates life, and regrets it.'], ['Pride and Prejudice', 'Jane Austen', 'Stories', 'pride', 'c-roses', 'Elizabeth Bennet, Mr Darcy and the trouble with first impressions.'],
        ] as [$name, $author, $kind, $file, $art, $text]) {
            Storage::disk('public')->put($pdf = "ebook-files/book-{$file}.pdf", file_get_contents(database_path("seeders/art/book-{$file}.pdf")));
            Models\Ebook::firstOrCreate(['name' => $name], ['category_id' => $this->category('ebook', $kind, $art), 'author_name' => $author, 'description' => $text, 'pdf' => $pdf, 'poster' => $this->put($art, 'ebooks'), 'publish_date' => '2026-01-01']);
        }

        // Free films. The makers ask to be named.
        $blender = 'Blender Foundation, Creative Commons Attribution.';
        foreach ([
            ['Big Buck Bunny', 'Animation', 'bunny', '9m 56s', 'BigBuckBunny_124/Content/big_buck_bunny_720p_surround.mp4', "A gentle giant rabbit has had enough of three bullies. © {$blender}"],
            ['Sintel', 'Animation', 'sintel', '14m 48s', 'Sintel/sintel-2048-stereo_512kb.mp4', "A girl searches the world for the young dragon she once saved. © {$blender}"],
            ['Elephants Dream', 'Animation', 'dream', '10m 54s', 'ElephantsDream/ed_hd_512kb.mp4', "Two men walk through a machine that has no end. © {$blender}"],
            ['Tears of Steel', 'Science fiction', 'steel', '12m 14s', 'Tears-of-Steel/tears_of_steel_720p.mp4', "Fighters and scientists meet in Amsterdam to save the world from robots. © {$blender}"],
            ['The Immigrant', 'Classics', 'immigrant', '24m', 'CC_1917_06_17_TheImmigrant/CC_1917_06_17_TheImmigrant_512kb.mp4', 'Charlie Chaplin falls in love on the boat to New York. Silent film, 1917.'],
        ] as [$title, $kind, $art, $time, $url, $text]) {
            $t = Models\StreamTitle::firstOrCreate(['title' => $title], ['source_type' => 2, 'source_url' => "https://archive.org/download/{$url}", 'duration' => $time, 'description' => $text, 'poster' => $this->put("film-{$art}", 'streaming'), 'is_featured' => true, 'top_pickup' => true]);
            $t->categories()->syncWithoutDetaching([$this->category('streaming', $kind, "film-{$art}")]);
        }

        $songs = [];
        foreach ([['Sunny Side', 'sunny', 'z-3'], ['Rain on the Window', 'rain', 'v-street'], ['Desert Road', 'desert', 'v-desert'], ['Little Waltz', 'waltz', 'z-5'], ['Deep Focus', 'focus', 'o-book']] as [$title, $file, $art]) {
            $songs[] = Models\MusicSong::firstOrCreate(['title' => $title], ['artist' => 'Demo tunes', 'audio' => "demo/mu-{$file}.m4a", 'image' => $this->photo($art)])->id;
        }
        $old = Models\MusicSong::where('artist', 'Demo tunes')->whereNotIn('id', $songs)->pluck('id')->all();
        foreach ([['New songs', [...$songs, ...$old]], ['For you', [...array_reverse($songs), ...$old]]] as [$title, $ids]) {
            Models\MusicSection::where('title', $title)->first()?->songs()->syncWithoutDetaching($ids);
        }
        foreach ([['Calm evenings', 'To slow down', 'square', [$songs[1], $songs[4], ...array_slice($old, 1, 1)], 3], ['On the road', 'Windows down', 'list_view', [$songs[0], $songs[2], $songs[3], ...array_slice($old, 2)], 4]] as [$title, $short, $layout, $ids, $sort]) {
            Models\MusicSection::firstOrCreate(['title' => $title], ['short_title' => $short, 'layout' => $layout, 'sort' => $sort])->songs()->syncWithoutDetaching($ids);
        }
    }

    private function social(): void
    {
        $words = ['Beautiful!', 'I want to go there too.', 'Great picture.', 'Made my day.', 'Where is this?', 'Love the colours.', 'So good!'];
        foreach ([
            ['Above the clouds at last', 1, 'v-mountain'], ['Best noodles in town', 1, 'f-ramen'], ['Sunday at the lake', 1, 'v-lake'], ['He thinks the box is his', 1, 'v-cat'], ['Sunset, no filter', 1, 'v-sunset'], ['New bike day!', 1, 'r-moto'],
            ['Baked these with my sister', 1, 'f-cupcake'], ['City lights', 1, 'v-city'], ['Morning walk', 1, 'k-walk'], ['Found this little one', 1, 'v-bird'], ['Concert of the year', 2, 'v-concert'], ['Waterfall in slow motion', 2, 'v-waterfall'],
            ['Fireworks over the river', 2, 'e-fire'], ['Ferris wheel at midnight', 2, 'v-wheel'], ['Coffee first', 3, 'f-latte'], ['On the road again', 3, 'r-jeep'],
        ] as $i => [$title, $type, $art]) {
            $p = Models\SocialPost::create(['user_id' => $this->people[$i % 12]->id, 'title' => $title, 'type' => $type, 'image' => $this->put($art, 'social'), 'total_view' => 40 + crc32($title) % 900, 'total_share' => crc32($title) % 12]);
            $p->forceFill(['created_at' => now()->subHours(3 + (15 - $i) * 5)])->saveQuietly();
            foreach (array_slice($this->people, $i % 5, 3 + $i % 5) as $k => $u) {
                $p->likes()->create(['user_id' => $u->id]);
                $k < 2 && $p->comments()->create(['user_id' => $u->id, 'comment' => $words[($i + $k) % count($words)]]);
            }
        }

        $post = function (string $app, string $title, string $text, string $art, array $answers = []): void {
            $u = $this->pick($this->people);
            $add = fn (User $u, string $title, string $text, string $art, ?Models\FeedPost $to) => tap(Models\FeedPost::create(['app' => $app, 'user_id' => $u->id, 'short_name' => Str::slug(Str::before($u->name, ' ')), 'long_name' => $title, 'body' => $text, 'image_url' => $art ? 'storage/'.$this->photo($art) : '', 'parent_id' => $to?->id, 'root_id' => $to?->id]),
                fn ($p) => $p->forceFill(['created_at' => now()->subMinutes($this->minutes -= 37)])->saveQuietly());
            $first = $add($u, $title, $text, $art, null);
            foreach ($answers as $a) {
                $add($this->pick($this->people), '', $a, '', $first);
            }
        };
        foreach ([
            ['Weekend plans', 'Two days, no phone, one tent. See you on Monday.', 'b-tent', ['Take me with you!', 'Enjoy the quiet.']], ['Cooking', 'First homemade karahi. The smoke alarm agrees that it was hot.', 'f-curry', ['Looks delicious.']], ['Small win', 'Learned ten new words in Spanish today.', '', ['Muy bien!', 'Which app do you use?']],
            ['Traffic', 'Forty minutes for four kilometres. Next time I walk.', '', ['Same here.']], ['Match day', 'The stadium is already full an hour before the start.', 'e-match', ['Who do you think will win?']], ['Reading', 'Finished Treasure Island in one night. Worth it.', 'o-book', []],
            ['Garden', 'The first flowers of the year are here.', 'v-flower', ['So pretty.']], ['Work from home', 'New desk, same coffee.', 't-desk', []], ['Istanbul', 'Look up when you walk into a mosque here.', 'v-istanbul', ['On my list!', 'What a ceiling.']],
        ] as [$t, $x, $art, $a]) {
            $post('twitter', $t, $x, $art, $a);
        }
        foreach ([
            ['Brooklyn mornings', 'Steel, stone and a cold wind.', 'v-newyork', ['Iconic.']], ['Sweet box', 'Six flavours, one difficult decision.', 'f-donut', ['The pink one!']], ['Dunes', 'Nobody else for miles.', 'v-desert', []], ['Old but gold', 'Found her in a side street.', 'r-classic', ['What a beauty.']], ['Green corner', 'My window sill is now a jungle.', 'c-plant', []],
            ['Bridge walk', 'Do not look down.', 'v-hike', ['No way!']], ['Tea time by the sea', 'Slow afternoon.', 'b-beach', []], ['Home', 'Finally hung the curtains.', 'h-7', ['So cosy.']], ['Breakfast club', 'Eggs, toast and good company.', 'f-breakfast', []], ['Night market', 'One of everything, please.', 'e-market', ['Save some for me.']],
        ] as [$t, $x, $art, $a]) {
            $post('instagram', $t, $x, $art, $a);
        }
        foreach ([
            ['What is the best street food in Lahore?', 'I have one evening. Where should I start?', 'e-market', ['Start with samosas near the old gate.', 'Grilled fish, always.', 'Leave room for dessert.']], ['How do you keep plants alive?', 'Mine last two weeks at most. What am I doing wrong?', 'c-plant', ['Less water!', 'More light, turn the pot every week.']],
            ['Is a folding bike good for commuting?', 'Six kilometres each way with a train in between.', 'r-folding', ['Yes, best thing I ever bought.', 'Check the weight first.']], ['Which book did you read twice?', 'Looking for something for a long flight.', 'q-2', ['The Adventures of Sherlock Holmes.', 'Pride and Prejudice.']],
            ['Show your desk set-up', 'I will start: small, white and full of cables.', 't-desk', ['Very clean.']], ['First time camping, any tips?', 'We leave on Friday with two children.', 'b-tent', ['Warm socks.', 'Try the tent at home first.']], ['Learning guitar at 40', 'Three months in and I can play four songs.', 'c-guitar', ['Great, keep going!']],
        ] as [$t, $x, $art, $a]) {
            $post('reddit', $t, $x, $art, $a);
        }
    }

    // ---- doctors and lawyers ----

    private function expert(string $name, string $kind, string $art, int $i, User $like): User
    {
        return User::create(['name' => $name, 'email' => Str::slug(str_replace('Dr. ', '', $name), '.')."@{$kind}s.superapp.test", 'phone' => '+92300000'.($kind === 'doctor' ? '07' : '08').str_pad((string) $i, 2, '0', STR_PAD_LEFT), 'role' => 'client', 'type' => $kind, 'is_active' => true, 'country_code' => 'PK', 'password' => Str::random(40), 'photo' => $this->photo($art)]);
    }

    private function experts(User $customer): void
    {
        // "Sample profile" stays in every text: these people do not exist and nobody should rely on them.
        $sample = 'Sample profile for testing.';
        foreach (['doctor' => ['Demo General', 'Family doctor for all ages: check-ups, fever, diabetes and advice.'], 'doctor.heart' => ['Demo Heart', 'Heart specialist: ECG, blood pressure and follow-up after surgery.'], 'doctor.child' => ['Demo Children', 'Doctor for babies and children: growth, vaccines and allergies.'], 'doctor.skin' => ['Demo Skin', 'Skin specialist: acne, eczema and mole checks.']] as $mail => [$_, $about]) {
            Models\DocDoctor::whereHas('user', fn ($u) => $u->where('email', "{$mail}@superapp.test"))->where('about', 'like', 'Demo doctor.%')->update(['about' => "{$about} {$sample}"]);
        }
        foreach (['Dr. Demo General' => 'Dr. Hassan Raza', 'Dr. Demo Heart' => 'Dr. Naila Rehman', 'Dr. Demo Children' => 'Dr. Yasir Nawaz', 'Dr. Demo Skin' => 'Dr. Areeba Khan', 'Demo Lawyer One' => 'Adnan Mirza', 'Demo Lawyer Two' => 'Sana Rafique', 'Demo Lawyer Three' => 'Haris Javed', 'Demo Lawyer Four' => 'Komal Shah'] as $old => $new) {
            User::where('name', $old)->where('email', 'like', '%@superapp.test')->update(['name' => $new]);
        }
        $spec = Models\DocSpeciality::pluck('id', 'name');
        foreach ([
            ['Dr. Imran Qureshi', 'l-4', 'Heart', 45, 'Cardiologist with a calm way of explaining things.', 'ECG, stress test, second opinion', 'Jail Road, Lahore'], ['Dr. Farah Siddiqui', 'l-12', 'General Medicine', 22, 'General physician with a focus on women\'s health.', 'Check-up, thyroid, diabetes', 'Gulberg, Lahore'], ['Dr. Sana Javed', 'l-10', 'Children', 28, 'Children\'s doctor who takes her time.', 'Vaccines, growth, nutrition', 'Johar Town, Lahore'],
            ['Dr. Faisal Mir', 'd-5', 'Skin', 35, 'Skin and hair specialist.', 'Acne, hair loss, laser', 'DHA, Lahore'], ['Dr. Rehan Aziz', 'd-6', 'Teeth', 26, 'Dentist for gentle treatment of anxious patients.', 'Whitening, braces, check-up', 'Garden Town, Lahore'],
        ] as $i => [$name, $art, $kind, $fee, $about, $services, $address]) {
            if (! isset($spec[$kind])) {
                continue;
            }
            $d = Models\DocDoctor::create(['user_id' => $this->expert($name, 'doctor', $art, $i, $customer)->id, 'doc_speciality_id' => $spec[$kind], 'image' => $this->put($art, 'doctor'), 'about' => "{$about} {$sample}", 'services' => $services, 'healthcare' => 'Walk-in and booked visits',
                'working_time' => '9:00 to 17:00, every day', 'address' => $address, 'lat' => 31.5204 + sin($i * 2.4) * .035, 'lon' => 74.3587 + cos($i * 2.4) * .035, 'fee' => $fee]);
            foreach (range(0, 6) as $day) {
                $d->schedules()->createMany([['day' => $day, 'start_time' => '09:00', 'end_time' => '12:00', 'duration' => 30], ['day' => $day, 'start_time' => '14:00', 'end_time' => '17:00', 'duration' => 30]]);
            }
        }
        foreach (Models\DocDoctor::all() as $i => $d) {
            foreach (array_slice($this->people, $i % 9, 3) as $u) {
                $d->reviews()->create(['user_id' => $u->id, 'rating' => $this->pick([5, 5, 4]), 'description' => $this->pick(['Kind and on time.', 'Listened carefully and explained everything.', 'Short wait, clean clinic.', 'Helped my son very quickly.']).self::SAMPLE]);
            }
        }

        $firms = [];
        foreach ([['Lex & Partners', 'q-9', 'Contracts, companies and tax since 1998.', 'Mall Road, Lahore'], ['Family First Law', 'q-8', 'Calm solutions for families.', 'Gulberg, Lahore']] as [$name, $art, $text, $address]) {
            $firms[] = Models\ConFirm::create(['name' => $name, 'slug' => Str::slug($name), 'description' => "{$text} {$sample}", 'address' => $address, 'image' => $this->put($art, 'law-firm'), 'is_featured' => true])->id;
        }
        $cat = Models\ConCategory::pluck('id', 'name');
        foreach ([
            ['Asad Mahmood', 'l-1', ['Company setup', 'Contracts'], 0, 55, 'Company law and contracts for small and large firms.'], ['Rabia Anwar', 'l-3', ['Divorce', 'Child custody'], 1, 35, 'Family law with patience and clear words.'], ['Salman Khalid', 'l-5', ['Defence', 'Bail'], 0, 60, 'Criminal defence, day and night.'],
            ['Mehwish Tahir', 'l-14', ['Contracts', 'Rent'], 0, 40, 'Rent, leases and work contracts.'],
        ] as $i => [$name, $art, $kinds, $firm, $fee, $text]) {
            $l = Models\ConLawyer::create(['user_id' => $this->expert($name, 'lawyer', $art, $i, $customer)->id, 'con_firm_id' => $firms[$firm], 'description' => "{$text} {$sample}", 'address_line_1' => 'Mall Road', 'address_line_2' => 'Lahore', 'zip_code' => '54000', 'image' => $this->put($art, 'lawyer-image'), 'is_featured' => $i < 3]);
            $l->categories()->attach($cat->only($kinds)->values());
            foreach (range(0, 6) as $day) {
                $l->schedules()->createMany([['type' => 1, 'day' => $day, 'start_time' => '10:00', 'end_time' => '13:00', 'duration' => 30, 'fee' => $fee], ['type' => 2, 'day' => $day, 'start_time' => '15:00', 'end_time' => '18:00', 'duration' => 30, 'fee' => $fee - 10]]);
            }
            $l->schedules()->create(['type' => Models\ConSchedule::CHAT, 'fee' => $fee - 15]);
        }
        foreach (Models\ConLawyer::where('description', 'like', 'Demo lawyer.%')->get() as $l) {
            $l->update(['description' => "Clear advice, fair fees and an answer within a day. {$sample}"]);
        }
        foreach (Models\ConFirm::where('description', 'like', 'Demo law firm.%')->get() as $f) {
            $f->update(['description' => "A team of lawyers for every part of life. {$sample}"]);
        }
        foreach (Models\ConLawyer::all() as $i => $l) {
            foreach (array_slice($this->people, $i % 8, 3) as $u) {
                $l->reviews()->create(['user_id' => $u->id, 'rating' => $this->pick([5, 5, 4]), 'comment' => $this->pick(['Clear advice and quick answers.', 'Explained my options without big words.', 'Very well prepared.', 'Friendly and professional.']).self::SAMPLE]);
            }
        }
        $text = ['What to bring to your first meeting' => 'Bring your identity card, every letter you have received and a short list of dates. Write down your three most important questions.', 'Five things to check before you sign' => 'Names, dates, amounts, how the contract ends and what happens if somebody is late. If one of them is missing, ask.'];
        foreach ($text as $name => $body) {
            Models\ConPost::where(['name' => $name, 'description' => 'Demo post. Write your own in the admin panel.'])->update(['description' => $body]);
        }
        $lawyers = Models\ConLawyer::pluck('id');
        foreach ([['Buying a home: the papers you need', 'h-3', 'Ask for the title, the approved plan and proof that no tax is open. Compare the names on all three.'], ['Starting a company in five steps', 'h-office', 'Choose a name, choose a form, open an account, register for tax and write a simple agreement between the partners.'],
            ['Your rights as a tenant', 'h-8', 'A written contract, a receipt for the deposit and notice before anyone enters: these three protect you most.'], ['When a letter from the court arrives', 'q-7', 'Do not ignore it. Note the date it arrived, read the deadline and speak to a lawyer the same week.']] as $i => [$name, $art, $body]) {
            Models\ConPost::firstOrCreate(['name' => $name], ['con_lawyer_id' => $lawyers[$i % $lawyers->count()], 'description' => $body, 'image' => $this->put($art, 'lawyer-post')]);
        }
    }

    // ---- things to rent ----

    private function rides(): void
    {
        $owner = User::where('email', 'driver@gmail.com')->first();
        if (! $owner) {
            return;
        }
        $bikes = ['Road' => 'Light frame and thin tyres for fast roads.', 'City' => 'Upright and comfortable, with a basket.', 'Mountain' => 'Strong brakes and wide tyres for rough paths.', 'Electric' => 'Helps you up every hill, 60 km on one charge.', 'Motorbike' => 'Easy to ride in the city, helmet included.'];
        foreach (Models\BikeBike::where('details', 'Demo bike. Change it in the admin panel.')->get() as $b) {
            isset($bikes[$b->type]) && $b->update(['details' => $bikes[$b->type]]);
        }
        foreach ([
            ['Mint scooter', 'S50', 'Motorbike', 'Green', 14, 'r-scooter', 'Automatic, light and good for two.'], ['Red classic scooter', 'V125', 'Motorbike', 'Red', 18, 'r-scooter2', 'The most photographed bike in town.'], ['Electric cruiser', 'E1', 'Electric', 'Black', 32, 'r-m1', 'Silent and very quick.'],
            ['Highway cruiser', 'C750', 'Motorbike', 'Black', 38, 'r-m2', 'Low seat and a big tank for long trips.'], ['Sport 390', 'RC390', 'Motorbike', 'White', 34, 'r-m3', 'For experienced riders.'], ['Super sport', 'R6', 'Motorbike', 'Blue', 45, 'r-m4', 'Track feeling on the road.'],
            ['City naked bike', 'N200', 'Motorbike', 'Black', 24, 'r-moto', 'Agile and easy to park.'], ['Folding bicycle', 'F20', 'City', 'Turquoise', 5, 'r-folding', 'Fits under a train seat.'], ['Old town bicycle', 'O28', 'City', 'Blue', 4, 'r-bicycle', 'Three gears and a loud bell.'],
        ] as $i => [$name, $model, $type, $color, $price, $art, $text]) {
            Models\BikeBike::create(['owner_id' => $owner->id, 'name' => $name, 'model' => $model, 'type' => $type, 'seats' => $type === 'Motorbike' ? 2 : 1, 'color' => $color, 'buy_date' => '2026-02-01', 'details' => $text, 'number' => 'DEMO-'.(20 + $i), 'rent_price' => $price, 'owner_name' => $owner->name, 'photo' => $this->put($art, 'bikes/demo')]);
        }

        Models\CarRentalCar::where('description', 'Demo car. Change it in the admin panel.')->update(['description' => 'Clean, serviced and ready to go. Full tank at pick-up.']);
        [$types, $brands, $cities, $facilities] = [Models\CarRentalType::pluck('id', 'title'), Models\CarRentalBrand::pluck('id')->all(), Models\CarRentalCity::pluck('id', 'title'), Models\CarRentalFacility::pluck('id')->all()];
        if (! $brands || ! $cities->count()) {
            return;
        }
        $types = $types->union(['Sedan' => Models\CarRentalType::firstOrCreate(['title' => 'Sedan'], ['image' => $this->put('r-c9', 'carrental/demo')])->id, 'Sport' => Models\CarRentalType::firstOrCreate(['title' => 'Sport'], ['image' => $this->put('r-c8', 'carrental/demo')])->id]);
        foreach ([
            ['Blue Mini Classic', 'r-c5', 'Hatchback', 'Lahore', 24, 38, 85, 1, true], ['White Family SUV', 'r-c10', 'SUV', 'Lahore', 52, 70, 180, 0, true], ['Silver Explorer', 'r-c4', 'SUV', 'Islamabad', 78, 98, 300, 1, false], ['Electric Sedan', 'r-c12', 'Electric', 'Karachi', 58, 76, 280, 2, true],
            ['Electric Roadster', 'r-c11', 'Electric', 'Lahore', 160, 200, 700, 2, true], ['Night Blue Sedan', 'r-c9', 'Sedan', 'Lahore', 95, 120, 420, 0, true], ['Black Business Sedan', 'r-c2', 'Sedan', 'Karachi', 130, 155, 440, 0, false], ['Grey Estate', 'r-c14', 'Sedan', 'Islamabad', 110, 135, 560, 0, false],
            ['Yellow GT', 'r-c8', 'Sport', 'Lahore', 240, 290, 510, 0, true], ['Black Muscle', 'r-c1', 'Sport', 'Karachi', 150, 185, 450, 0, false], ['Red Super Car', 'r-c6', 'Sport', 'Islamabad', 390, 450, 780, 0, true], ['Blue Pick-up', 'r-pick', 'SUV', 'Lahore', 70, 90, 290, 1, false],
        ] as $i => [$title, $art, $type, $city, $price, $driver, $hp, $fuel, $top]) {
            if (! isset($types[$type], $cities[$city])) {
                continue;
            }
            Models\CarRentalCar::create(['owner_id' => $owner->id, 'type_id' => $types[$type], 'brand_id' => $brands[$i % count($brands)], 'city_id' => $cities[$city], 'title' => $title, 'number' => 'DEMO-2'.str_pad((string) $i, 2, '0', STR_PAD_LEFT),
                'images' => [$this->put($art, 'carrental/demo'), $this->put('cr-inside', 'carrental/demo')], 'gallery' => [$this->put('cr-inside', 'carrental/demo')], 'facility_ids' => array_slice($facilities, 0, 2 + $i % 3), 'seats' => $type === 'Sport' ? 2 : 5, 'is_automatic' => $i % 4 !== 0,
                'driver_name' => $owner->name, 'driver_mobile' => $owner->phone, 'price' => $price, 'price_with_driver' => $driver, 'per_hour' => false, 'min_hours' => 1, 'engine_hp' => $hp, 'fuel' => $fuel, 'total_km' => 8000 + $i * 2300, 'description' => 'Clean, serviced and ready to go. Full tank at pick-up, 200 km a day included.',
                'address' => ['Lahore' => 'Main Boulevard, Lahore', 'Karachi' => 'Clifton, Karachi', 'Islamabad' => 'Blue Area, Islamabad'][$city], 'lat' => ['Lahore' => 31.5204, 'Karachi' => 24.8138, 'Islamabad' => 33.7104][$city] + $i * .003, 'lng' => ['Lahore' => 74.3587, 'Karachi' => 67.03, 'Islamabad' => 73.0561][$city] + $i * .002, 'is_featured' => $top]);
        }
    }

    private function fitness(): void
    {
        $sort = (int) Models\FitnessTerm::max('sort');
        $term = function (string $kind, string $title, string $art = '') use (&$sort): int {
            return Models\FitnessTerm::firstOrCreate(['kind' => $kind, 'title' => $title], ['image' => $art ? $this->put($art, 'fitness') : null, 'sort' => ++$sort])->id;
        };
        [$chest, $arms, $legs, $core, $back] = [$term('body_part', 'Chest', 'fit-chest'), $term('body_part', 'Arms', 'fit-arms'), $term('body_part', 'Legs', 'fit-legs'), $term('body_part', 'Core', 'fit-core'), $term('body_part', 'Back', 'x-6')];
        [$none, $bells, $mat, $bar, $machine] = [$term('equipment', 'No equipment', 'fit-none'), $term('equipment', 'Dumbbells', 'fit-dumbbell'), $term('equipment', 'Exercise mat', 'fit-mat'), $term('equipment', 'Barbell', 'x-2'), $term('equipment', 'Machine', 'x-tread')];
        [$easy, $medium, $hard] = [$term('level', 'Beginner', 'fit-level1'), $term('level', 'Intermediate', 'fit-level2'), $term('level', 'Advanced', 'fit-level3')];
        [$strength, $cardio, $flex] = [$term('workout_type', 'Strength', 'fit-strength'), $term('workout_type', 'Cardio', 'fit-cardio'), $term('workout_type', 'Yoga', 'x-4')];
        $clip = 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';
        $sets = fn (int $c, int $reps, int $time, string $kg = '') => array_fill(0, $c, ['reps' => (string) $reps, 'time' => (string) $time, 'rest' => '20', 'weight' => $kg]);
        $ex = Models\FitnessExercise::pluck('id', 'title')->all();
        foreach ([
            ['Deadlift', 'x-2', $sets(4, 8, 40, '40'), null, $bar, $hard, [$back, $legs], 'Feet under the bar, straight back, push the floor away and stand up.'], ['Barbell squat', 'x-6', $sets(4, 10, 45, '30'), null, $bar, $hard, [$legs, $core], 'Rest the bar on your upper back. Sit down between your heels, then drive up.'],
            ['Crunch', 'x-3', $sets(3, 20, 30), null, $mat, $easy, [$core], 'Lift only your shoulders. Breathe out on the way up.'], ['Kneeling leg lift', 'x-5', $sets(3, 15, 35), null, $mat, $easy, [$legs, $core], 'On hands and knees, stretch one leg back and up.'],
            ['One-arm dumbbell press', 'x-10', $sets(3, 10, 40, '8'), null, $bells, $medium, [$arms, $core], 'Press the weight straight up and follow it with your eyes.'], ['Heavy curl', 'x-8', $sets(4, 8, 40, '12'), null, $bells, $hard, [$arms], 'Slow up, slower down. Elbows stay still.'],
            ['Battle ropes', 'x-9', $sets(4, 0, 30), null, $machine, $hard, [$arms, $back], 'Fast waves with bent knees and a tight belly.'], ['Stair run', 'x-7', null, '00:04:00', $none, $medium, [$legs], 'Run up, walk down. Hold on to nothing.'], ['Treadmill run', 'x-tread', null, '00:10:00', $machine, $easy, [$legs], 'Start with two minutes of walking.'], ['Downward dog', 'x-4', null, '00:01:30', $mat, $easy, [$back, $legs], 'Hands and feet on the floor, hips high. Breathe.'],
        ] as [$title, $art, $list, $time, $tool, $level, $parts, $how]) {
            if (! isset($ex[$title])) {
                $e = Models\FitnessExercise::create(['title' => $title, 'image' => $this->put($art, 'fitness'), 'video_url' => $clip, 'type' => $list ? 'sets' : 'duration', 'based' => $list && $list[0]['reps'] !== '0' ? 'reps' : 'time', 'duration' => $time, 'sets' => $list, 'equipment_id' => $tool, 'level_id' => $level, 'instruction' => "<p>{$how}</p>", 'tips' => '<p>Warm up first and stop if anything hurts.</p>']);
                $e->bodyParts()->attach($parts);
                $ex[$title] = $e->id;
            }
        }
        foreach (['First week' => 'Three easy days to get your body moving.', 'Stronger arms' => 'Two days for biceps, shoulders and chest.', 'Quick sweat' => 'Fifteen minutes, no equipment.'] as $title => $text) {
            Models\FitnessWorkout::where(['title' => $title, 'description' => 'Demo workout. Change it in the admin panel.'])->update(['description' => $text]);
        }
        foreach ([
            ['Full body power', 'x-1', $hard, $strength, 'Heavy lifts, long breaks, four days.', [['Deadlift', 'Push up'], ['Barbell squat', 'Crunch'], [], ['Heavy curl', 'Battle ropes']]], ['Morning yoga', 'x-4', $easy, $flex, 'Wake up gently, ten minutes a day.', [['Downward dog', 'Kneeling leg lift'], ['Downward dog', 'Crunch']]],
            ['Run your first 5 km', 'x-11', $easy, $cardio, 'From walking to running in small steps.', [['Jog in place', 'Treadmill run'], [], ['Treadmill run', 'Stair run']]], ['Legs and core', 'x-7', $medium, $strength, 'For hills, stairs and long days.', [['Squat', 'Plank'], ['Stair run', 'Kneeling leg lift']]], ['Home, no equipment', 'x-5', $easy, $strength, 'A mat and two square metres are enough.', [['Push up', 'Crunch', 'Squat'], ['Plank', 'Mountain climber']]],
        ] as [$title, $art, $level, $type, $text, $days]) {
            $w = Models\FitnessWorkout::firstOrCreate(['title' => $title], ['image' => $this->put($art, 'fitness'), 'level_id' => $level, 'workout_type_id' => $type, 'description' => $text]);
            if (! $w->wasRecentlyCreated) {
                continue;
            }
            foreach ($days as $i => $names) {
                $day = $w->days()->create(['sequence' => $i + 1, 'is_rest' => ! $names]);
                foreach (array_values(array_filter($names, fn ($x) => isset($ex[$x]))) as $j => $x) {
                    $day->exercises()->create(['fitness_exercise_id' => $ex[$x], 'sequence' => $j + 1]);
                }
            }
        }
        [$light, $morning, $protein, $drinks] = [$term('diet_category', 'Light meals', 'fit-salad'), $term('diet_category', 'Breakfast', 'fit-breakfast'), $term('diet_category', 'High protein', 'f-steak'), $term('diet_category', 'Drinks', 'f-smoothie')];
        Models\FitnessDiet::where('description', '<p>Demo recipe.</p>')->update(['description' => '<p>Prepare everything first, then cook on medium heat. Season at the end.</p>']);
        foreach ([
            ['Avocado toast', 'f-toast', $morning, 310, 32, 9, 17, '7 min', ['Sourdough', 'Avocado', 'Lemon', 'Chilli flakes'], 'Toast the bread, mash the avocado with lemon and salt, spread and serve.'], ['Berry oat bowl', 'f-oats', $morning, 360, 58, 12, 9, '6 min', ['Oats', 'Milk', 'Strawberries', 'Blueberries', 'Nuts'], 'Warm the oats in milk for five minutes. Add the fruit cold.'],
            ['Steak with roast vegetables', 'f-steak', $protein, 520, 24, 46, 26, '30 min', ['Beef steak', 'Chickpeas', 'Carrots', 'Olive oil'], 'Roast the vegetables for 25 minutes, fry the steak for three minutes on each side.'], ['Grilled fish', 'f-fish', $protein, 390, 8, 42, 20, '25 min', ['Whole fish', 'Lemon', 'Chilli', 'Salad'], 'Cut the skin, rub in the spices and grill for ten minutes on each side.'],
            ['Greek salad', 'f-salad', $light, 240, 12, 8, 18, '10 min', ['Cucumber', 'Tomato', 'Olives', 'White cheese'], 'Cut everything into large pieces. Oil and oregano on top.'], ['Tomato avocado soup', 'f-soup', $light, 210, 22, 5, 11, '20 min', ['Tomatoes', 'Avocado', 'Onion', 'Lime'], 'Cook tomatoes and onion for 15 minutes, blend, add avocado.'],
            ['Fruit and yogurt bowl', 'f-fruitbowl', $morning, 270, 44, 10, 5, '8 min', ['Yogurt', 'Apple', 'Mango', 'Pomegranate'], 'Yogurt first, fruit on top, a little honey.'], ['Papaya smoothie', 'f-smoothie', $drinks, 180, 36, 5, 2, '4 min', ['Papaya', 'Yogurt', 'Ice'], 'Blend for one minute and drink at once.'], ['Green mint drink', 'f-mint', $drinks, 70, 16, 1, 0, '4 min', ['Mint', 'Lemon', 'Honey', 'Ice'], 'Crush the mint with lemon, add ice and water.'],
        ] as [$title, $art, $cat, $kcal, $carbs, $prot, $fat, $time, $items, $how]) {
            Models\FitnessDiet::firstOrCreate(['title' => $title], ['image' => $this->put($art, 'fitness'), 'category_id' => $cat, 'calories' => $kcal, 'carbs' => $carbs, 'protein' => $prot, 'fat' => $fat, 'servings' => 1, 'total_time' => $time, 'is_featured' => $kcal > 300, 'ingredients' => '<ul><li>'.implode('</li><li>', $items).'</li></ul>', 'description' => "<p>{$how}</p>"]);
        }
        [$gear, $bottle, $wear] = [$term('product_category', 'Gear', 'fit-gear'), $term('product_category', 'Bottles', 'fit-bottle'), $term('product_category', 'Clothes and shoes', 'x-shoes')];
        foreach ([['Running shoes', 'x-shoes', $wear, 59, 'Soft heel and light upper.'], ['Training hoodie', 'c-hoodie', $wear, 36, 'Keeps you warm between sets.'], ['Weight bench', 'x-bench', $gear, 130, 'Five back positions, folds flat.'], ['Battle rope', 'x-9', $gear, 48, 'Nine metres, thick grip.'], ['Steel bottle 600 ml', 'c-bottle', $bottle, 13, 'Cold for 24 hours.'], ['Sport watch', 'c-smartwatch', $gear, 89, 'Counts steps, laps and sleep.']] as [$title, $art, $cat, $price, $text]) {
            Models\FitnessProduct::firstOrCreate(['title' => $title], ['image' => $this->put($art, 'fitness'), 'category_id' => $cat, 'price' => $price, 'affiliate_link' => 'https://example.com/', 'description' => "<p>{$text}</p>"]);
        }
    }

    private function giving(User $customer): void
    {
        foreach ([[Models\FundraisingCampaign::class, 'description', '<p>Demo campaign. Change it in the admin panel.</p>'], [Models\FundraisingEvent::class, 'details', '<p>Demo event.</p>']] as [$model, $column, $tail]) {
            $model::where($column, 'like', "%{$tail}")->get()->each(fn ($x) => $x->update([$column => str_replace($tail, '<p>Sample entry for testing.</p>', $x->$column)]));
        }
        foreach ([
            ['Warm meals this winter', 3000, 'n-2', 'Food parcels with rice, lentils, oil and tea for families who have lost their income.'], ['A smile for every child', 4500, 'n-1', 'Toys, clothes and one happy day a month for children in care.'], ['School for girls in the valley', 9000, 'n-6', 'Two classrooms, a teacher and books for sixty girls.'],
            ['Ten thousand trees', 6000, 'n-7', 'Young trees for bare hills, planted and watered by local people.'], ['Shelter for street dogs', 2000, 'n-5', 'Food, vaccines and a dry place to sleep.'], ['Visits for lonely seniors', 1500, 'n-old', 'Company, shopping help and a warm meal every week.'],
        ] as $i => [$title, $goal, $art, $text]) {
            $c = Models\FundraisingCampaign::create(['title' => $title, 'goal' => $goal, 'image' => $this->put($art, 'fundraising'), 'description' => "<p>{$text}</p><p>Sample entry for testing.</p>"]);
        }
        foreach (Models\FundraisingCampaign::all() as $i => $c) {
            foreach (array_slice($this->people, $i % 7, 3 + $i % 4) as $k => $u) {
                Models\FundraisingDonation::create(['fundraising_campaign_id' => $c->id, 'user_id' => $u->id, 'amount' => round($c->goal * (.04 + (($i + $k) % 5) * .03), 2)]);
            }
        }
        $cat = fn (string $name) => Models\FundraisingEventCategory::firstOrCreate(['name' => $name])->id;
        foreach ([['Volunteer meeting', 'Community', 7, 'n-8', 'Come and see how you can help. Tea is on us.'], ['Benefit concert', 'Music', 18, 'e-1', 'Three bands play for the school project.'], ['Charity football match', 'Sport', 26, 'w-2', 'Teachers against parents. Every goal is a donation.'], ['Art for good', 'Culture', 35, 'e-8', 'Local painters sell their work, half of it goes to the children.']] as [$title, $kind, $days, $art, $text]) {
            Models\FundraisingEvent::create(['title' => $title, 'fundraising_event_category_id' => $cat($kind), 'starts_at' => now()->addDays($days)->setTime(17, 0), 'image' => $this->put($art, 'fundraising'), 'details' => "<p>{$text}</p><p>Sample entry for testing.</p>"]);
        }
    }

    private function interior(): void
    {
        $add = fn (string $kind, string $name, string $art, array $more = []) => Models\InteriorItem::create(['kind' => $kind, 'name' => $name, 'photo' => $this->put($art, 'interior/demo')] + $more);
        foreach ([['Casa Bianca', 'White rooms, warm wood and lots of light.', 'h-6'], ['Loft & Co', 'Furniture for city flats.', 'h-9'], ['The Green Corner', 'Plants, pots and garden chairs.', 'c-plant']] as [$name, $text, $art]) {
            $add('shop', $name, $art, ['description' => $text]);
        }
        foreach ([
            ['Emerald Sofa', 449.99, 'Three deep seats in green velvet with slim wooden legs.', 't-sofa'], ['Button Back Armchair', 169.99, 'A small armchair with a high back for your reading corner.', 't-chair2'], ['Round Café Table', 129.99, 'White top on oak legs, for two or three people.', 't-table'], ['Oak Wardrobe', 329.99, 'Two doors, one drawer and a rail for long clothes.', 't-ward'],
            ['Architect Lamp', 34.99, 'Turns and bends in every direction.', 't-lamp'], ['White Work Desk', 189.99, 'Room for a screen, papers and coffee.', 't-desk'], ['Persian Style Rug', 109.99, 'Short pile in soft grey and gold.', 't-rug'], ['Halo Mirror', 94.99, 'Oval mirror with light all around the edge.', 'c-mirror'], ['Clay Ring Vase', 24.99, 'Hand-formed, for one or two dry stems.', 'c-vase'],
            ['Floral Cushion Pair', 19.99, 'Cotton covers with a zip.', 'c-pillow'], ['Station Clock', 39.99, 'Quiet movement and Roman numbers.', 'c-clock2'], ['Upholstered Bed', 520, 'High headboard, slats included.', 't-bed'],
        ] as [$name, $price, $text, $art]) {
            $add('product', $name, $art, ['description' => $text, 'price' => $price]);
        }
    }

    private function betting(): void
    {
        foreach (['City League starts again' => 'Ten teams, one trophy. The first round is on Friday evening.', 'Demo Cup teams are known' => 'Four teams have reached the last round of the cup.'] as $title => $text) {
            Models\BettingNews::where(['title' => $title, 'description' => 'Demo news. Change it in the admin panel.'])->update(['description' => $text]);
        }
        foreach ([['Full stands for the opening match', 'w-2', 'All tickets were gone within a day.'], ['Night training under the lights', 'w-3', 'The Red Lions prepare for the late kick-off.'], ['The trophy is in town', 'w-4', 'See it in the main square until Sunday.'], ['A hundred in his first game', 'w-5', 'The young batter needed only 84 balls.']] as [$title, $art, $text]) {
            Models\BettingNews::firstOrCreate(['title' => $title], ['image' => $this->put($art, 'betting'), 'description' => $text]);
        }
        $football = Models\BettingCategory::where('name', 'Football')->first();
        $cricket = Models\BettingCategory::where('name', 'Cricket')->first();
        if (! $football || ! $cricket) {
            return;
        }
        $league = fn ($c, $name) => $c->leagues()->firstOrCreate(['name' => $name])->id;
        foreach ([
            [$league($football, 'City League'), 'Blue Sharks', 'blue', 'Gold Tigers', 'gold', 7, [2.1, 3.1, 2.6]], [$league($football, 'City League'), 'Teal Waves', 'teal', 'Purple Stars', 'purple', 12, [1.9, 3.3, 2.9]], [$league($football, 'Champions Night'), 'Red Lions', 'red', 'Green Hawks', 'green', 9, [1.7, 3.4, 3.2]], [$league($football, 'Champions Night'), 'Gold Tigers', 'gold', 'Teal Waves', 'teal', 16, [2.3, 3, 2.3]],
            [$league($cricket, 'Demo Cup'), 'Blue Sharks', 'blue', 'Red Lions', 'red', 5, [1.8, 2.05]], [$league($cricket, 'Super Twenty'), 'Gold Tigers', 'gold', 'Purple Stars', 'purple', 10, [1.65, 2.3]], [$league($cricket, 'Super Twenty'), 'Green Hawks', 'green', 'Blue Sharks', 'blue', 14, [2, 1.85]],
        ] as $i => [$id, $one, $a, $two, $b, $days, $odds]) {
            $m = Models\BettingMatch::create(['betting_league_id' => $id, 'team_1' => $one, 'team_2' => $two, 'team_1_image' => $this->put("bt-{$a}", 'betting'), 'team_2_image' => $this->put("bt-{$b}", 'betting'), 'starts_at' => now()->addDays($i % 3 === 0 ? -1 : $days), 'ends_at' => now()->addDays(60 + $days)]);
            $q = $m->questions()->create(['question' => 'Who will win?']);
            foreach (count($odds) === 3 ? [$one, 'Draw', $two] : [$one, $two] as $k => $name) {
                $q->options()->create(['name' => $name, 'ratio' => $odds[$k]]);
            }
        }
    }
}
