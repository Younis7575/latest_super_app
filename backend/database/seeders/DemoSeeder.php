<?php

namespace Database\Seeders;

use App\Models;
use App\Services\WalletService;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

/**
 * Made-up shops and accounts for local testing, around Lahore. On a live server only with SEED_DEMO=true.
 * Accounts (password for all: DEMO_PASSWORD in .env; on a developer's computer 12345678 if that is empty):
 *   customer@superapp.test, vendor@superapp.test (Eats), driver@gmail.com (deliveries), taxi@superapp.test (rides),
 *   and one vendor for each other shop app: vendor.<slug>@superapp.test
 */
class DemoSeeder extends Seeder
{
    private const CATALOG = [
        'commerce' => ['City Mall Store', ['Fashion' => ['cat-fashion', ['Cotton Shirt' => ['p-shirt', 18, 14], 'Running Shoes' => ['p-shoes', 45, 0], 'Classic Watch' => ['p-watch', 60, 49]]], 'Electronics' => ['cat-electronics', ['Headphones' => ['p-headphones', 35, 29], 'Smart Phone' => ['p-phone', 220, 0]]], 'Home' => ['cat-home', ['Desk Lamp' => ['p-lamp', 22, 0]]]]],
        'food' => ['Tasty Corner', ['Burgers' => ['cat-burgers', ['Beef Burger' => ['p-burger', 7.5, 0], 'Chicken Burger' => ['p-burger', 6.5, 5.5]]], 'Pizza' => ['cat-pizza', ['Margherita Pizza' => ['p-pizza', 11, 0], 'Tikka Pizza' => ['p-pizza', 13, 11.5]]], 'Drinks' => ['cat-drinks', ['Fresh Coffee' => ['p-coffee', 3, 0], 'Ice Cream Cup' => ['p-icecream', 2.5, 0]]]]],
        'grocery' => ['Green Basket', ['Fruit and vegetables' => ['cat-fruit', ['Fresh Apples 1 kg' => ['p-apple', 3.2, 0]]], 'Bakery' => ['cat-bakery', ['Brown Bread' => ['p-bread', 1.8, 0]]], 'Dairy and basics' => ['cat-dairy', ['Eggs, 12 pack' => ['p-eggs', 2.9, 2.5], 'Basmati Rice 5 kg' => ['p-rice', 12, 0], 'Mineral Water 6 x 1.5 L' => ['p-water', 4, 0]]]]],
        'pharmacy' => ['Care Pharmacy', ['Medicine' => ['cat-medicine', ['Vitamin C Tablets' => ['p-pills', 5, 0], 'Honey Cough Syrup' => ['p-syrup', 4.5, 0]]], 'Personal care' => ['cat-care', ['Face Masks, 50 pack' => ['p-mask', 6, 5], 'Hand Soap' => ['p-soap', 2, 0]]]]],
        'booking' => ['Garden View Hotel', ['Rooms' => ['cat-rooms', ['Double Room' => ['p-room', 45, 0], 'Family Suite' => ['p-suite', 90, 79]]], 'Halls' => ['cat-halls', ['Event Hall' => ['p-hall', 250, 0]]]]],
        'service' => ['Home Helpers', ['Cleaning' => ['cat-cleaning', ['Home Cleaning' => ['p-clean', 12, 10]]], 'Repairs' => ['cat-repair', ['Plumber Visit' => ['p-plumb', 15, 0], 'Electrician Visit' => ['p-electric', 15, 0]]], 'Beauty' => ['cat-beauty', ['Haircut at Home' => ['p-hair', 10, 0]]]]],
    ];

    public function run(): void
    {
        if (Models\Vendor::exists()) {
            return;
        }
        DB::transaction(function () {
            $this->user('Demo Customer', 'customer@superapp.test', '+923000000001', 'client', ['photo' => 'demo/user-customer.jpg']);
            $wallet = Models\User::where('email', 'customer@superapp.test')->first();
            app(WalletService::class)->credit($wallet, 200, 'Demo balance');

            $n = 0;
            foreach (self::CATALOG as $slug => [$name, $cats]) {
                $this->shop($slug, $name, $cats, ++$n);
            }
            $this->parcel(++$n);

            $driver = $this->user('Demo Driver', 'driver@gmail.com', '+923000000002', 'driver', ['photo' => 'demo/user-driver.jpg', 'driver_type' => 'regular', 'is_online' => true]);
            $taxi = $this->user('Demo Taxi Driver', 'taxi@superapp.test', '+923000000003', 'driver', ['photo' => 'demo/user-driver.jpg', 'driver_type' => 'taxi', 'is_online' => true]);
            foreach ([[$driver, 'bike', 'CD 70', 'LEB 101'], [$taxi, 'mini', 'Alto', 'LEC 202']] as [$u, $type, $model, $reg]) {
                $u->vehicles()->create(['car_model_id' => Models\CarModel::where('name', $model)->value('id'), 'vehicle_type_id' => Models\VehicleType::where('slug', $type)->value('id'), 'reg_no' => $reg, 'color' => 'White', 'is_active' => true, 'verified' => true]);
            }

            $type = fn ($s) => Models\VendorType::where('slug', $s)->value('id');
            Models\Coupon::create(['code' => 'WELCOME10', 'description' => '10% off your order', 'discount' => 10, 'percentage' => true, 'max_coupon_amount' => 20, 'times' => 5, 'expires_on' => now()->addYear(), 'photo' => 'demo/'.Art::name('on-pay'), 'color' => '#343434']);
            foreach ([['Mall offers', 'ban-mall', 'commerce'], ['Hot meals', 'ban-food', 'food'], ['Fresh market', 'ban-market', 'grocery'], ['Ride across town', 'ban-ride', 'taxi']] as $i => [$title, $photo, $slug]) {
                Models\Banner::create(['name' => $title, 'photo' => 'demo/'.Art::name($photo), 'vendor_type_id' => $type($slug), 'vendor_id' => Models\Vendor::where('vendor_type_id', $type($slug))->value('id'), 'sort' => $i]);
            }
            $sale = Models\FlashSale::create(['name' => 'Flash sale', 'vendor_type_id' => $type('commerce'), 'expires_at' => now()->addMonths(6)]);
            $sale->products()->attach(Models\Product::where('discount_price', '>', 0)->whereHas('vendor', fn ($v) => $v->where('vendor_type_id', $type('commerce')))->pluck('id'));
            foreach ([['How do I place an order?', 'Open an app from the home screen, add items to your cart and check out.'], ['How do I become a driver or vendor?', 'Tap Create account and choose the kind of account you want.']] as [$title, $body]) {
                Models\Faq::create(compact('title', 'body'));
            }
        });
    }

    private function user(string $name, string $email, string $phone, string $role, array $more = []): Models\User
    {
        return Models\User::create(compact('name', 'email', 'phone', 'role') + ['password' => config('demo.password') ?? throw new \RuntimeException('Set DEMO_PASSWORD'), 'country_code' => 'PK'] + $more);
    }

    private function vendor(string $slug, string $name, int $n): Models\Vendor
    {
        $v = Models\Vendor::create([
            'vendor_type_id' => Models\VendorType::where('slug', $slug)->value('id'), 'name' => $name, 'description' => "{$name}, demo shop",
            'phone' => '+9242000000'.str_pad((string) $n, 2, '0', STR_PAD_LEFT), 'email' => "shop.{$slug}@superapp.test", 'address' => 'Gulberg, Lahore',
            'latitude' => 31.5204 + $n * 0.004, 'longitude' => 74.3587 - $n * 0.003, 'logo' => 'demo/'.Art::name("logo-{$slug}"), 'feature_image' => 'demo/'.Art::name("shop-{$slug}"),
            'base_delivery_fee' => 1, 'delivery_fee' => 0.5, 'charge_per_km' => true, 'delivery_range' => 50, 'tax' => 5, 'commission' => 10,
            'allow_schedule_order' => in_array($slug, ['booking', 'service'], true), 'prepare_time' => '15-20', 'delivery_time' => '20-40', 'featured' => true, 'is_active' => true,
        ]);
        $this->user("{$name} Manager", $slug === 'food' ? 'vendor@superapp.test' : "vendor.{$slug}@superapp.test", '+9230000001'.str_pad((string) $n, 2, '0', STR_PAD_LEFT), 'manager', ['vendor_id' => $v->id, 'photo' => 'demo/user-vendor.jpg']);

        return $v;
    }

    private function shop(string $slug, string $name, array $cats, int $n): void
    {
        $v = $this->vendor($slug, $name, $n);
        $asService = in_array($slug, ['service', 'booking'], true);
        foreach ($cats as $title => [$photo, $items]) {
            $c = Models\Category::create(['vendor_type_id' => $v->vendor_type_id, 'name' => $title, 'photo' => 'demo/'.Art::name($photo), 'color' => $v->vendorType->color]);
            $v->categories()->attach($c);
            $menu = $slug === 'food' ? $v->menus()->create(['name' => $title, 'photo' => 'demo/'.Art::name($photo)]) : null;
            foreach ($items as $item => [$img, $price, $sale]) {
                $data = ['vendor_id' => $v->id, 'category_id' => $c->id, 'name' => $item, 'price' => $price, 'discount_price' => $sale, 'description' => "<p>{$item} from {$name}.</p>", 'photos' => ['demo/'.Art::name($img)]];
                if ($asService) {
                    Models\Service::create($data + ['duration' => $slug === 'booking' ? 'day' : ($item === 'Home Cleaning' ? 'hour' : 'fixed'), 'location' => $slug === 'service']);

                    continue;
                }
                $p = Models\Product::create($data + ['available_qty' => 100, 'featured' => $sale > 0]);
                $menu?->products()->attach($p);
                if (str_contains($item, 'Pizza')) {
                    $size = $p->optionGroups()->create(['name' => 'Size', 'required' => true]);
                    $size->options()->createMany([['name' => 'Medium', 'price' => 0], ['name' => 'Large', 'price' => 4]]);
                    $p->optionGroups()->create(['name' => 'Extras', 'multiple' => true])->options()->createMany([['name' => 'Extra cheese', 'price' => 1.5], ['name' => 'Olives', 'price' => 1]]);
                }
            }
        }
    }

    private function parcel(int $n): void
    {
        $v = $this->vendor('parcel', 'Swift Couriers', $n);
        foreach (Models\PackageType::all() as $i => $t) {
            $v->packageTypePricings()->create(['package_type_id' => $t->id, 'base_price' => 2 + $i * 2, 'size_price' => 0.5, 'price_per_kg' => true, 'distance_price' => 0.4, 'price_per_km' => true, 'field_required' => $i > 0]);
        }
    }
}
