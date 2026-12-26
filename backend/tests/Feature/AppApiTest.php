<?php

namespace Tests\Feature;

use App\Models;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

/** Walks through the app the way its screens call the API. */
class AppApiTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        cache()->flush();
        Storage::fake('public');
        Storage::fake('local');
        Http::preventStrayRequests();
    }

    /** A real server forgets the signed-in user between requests; so must the test. */
    public function call($method, $uri, $parameters = [], $cookies = [], $files = [], $server = [], $content = null)
    {
        $this->app['auth']->forgetGuards();

        return parent::call($method, $uri, $parameters, $cookies, $files, $server, $content);
    }

    private function as(string $email): static
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken(User::where('email', $email)->first()->createToken('t')->plainTextToken);
    }

    private function type(string $slug): int
    {
        return Models\VendorType::where('slug', $slug)->value('id');
    }

    private function address(string $email = 'customer@superapp.test', float $lat = 31.53): int
    {
        return $this->as($email)->postJson('/api/delivery/addresses', ['name' => 'Home', 'address' => 'Street 1', 'latitude' => $lat, 'longitude' => 74.36, 'is_default' => 1])->assertOk()->json('data.id');
    }

    private function cart(string $name, int $qty = 1, array $options = []): array
    {
        $p = Models\Product::where('name', $name)->first();

        return ['vendor_id' => $p->vendor_id, 'products' => [['selected_qty' => $qty, 'price' => 0.01, 'product' => ['id' => $p->id], 'options_ids' => $options]]];
    }

    private function method(string $slug): int
    {
        return Models\PaymentMethod::where('slug', $slug)->value('id');
    }

    public function test_home_lists_all_75_apps_and_public_pages_load(): void
    {
        $this->getJson('/api/vendor/types')->assertOk()->assertJsonCount(75)->assertJsonPath('0.slug', 'commerce');
        Models\VendorType::where('slug', 'betting')->update(['is_active' => false]);
        $this->getJson('/api/vendor/types')->assertJsonCount(74);

        $this->getJson('/api/app/settings')->assertOk()->assertJsonPath('strings.enableEmailLogin', true)->assertJsonPath('colors.primaryColor', '#343434');
        $t = $this->type('food');
        foreach (['app/onboarding?type=customer', 'app/faqs?type=customer', 'vehicle/types', 'partner/car/makes', 'partner/car/models', 'cancellation/reasons', 'banners', "categories?vendor_type_id={$t}", 'vendors?type=top', 'vendors?type=best&latitude=31.5&longitude=74.3', 'products?type=best', 'products?type=you', 'services', 'services?page=1', "search/data?vendor_type_id={$t}", 'flash/sales', 'coupons', 'payment/methods', 'package/types'] as $url) {
            $this->assertNotEmpty($this->getJson("/api/{$url}")->assertOk()->json() ?? [1], $url);
        }
        foreach (['vendor', 'product', 'service'] as $type) {
            $this->assertNotEmpty($this->getJson("/api/search?merge=1&type={$type}&keyword=a")->assertOk()->json('data'), $type);
        }
        foreach (Models\Vendor::pluck('id') as $id) {
            $this->getJson("/api/vendors/{$id}")->assertOk()->assertJsonStructure(['vendor_type' => ['slug'], 'menus', 'categories', 'created_at']);
        }
    }

    public function test_customer_driver_and_vendor_can_register_and_sign_in(): void
    {
        $person = fn ($n) => ['name' => "User {$n}", 'email' => "u{$n}@example.test", 'phone' => "+92311111111{$n}", 'password' => 'secret123'];
        $this->postJson('/api/register', $person(1) + ['role' => 'admin'])->assertOk()->assertJsonPath('user.role_name', 'client')->assertJsonStructure(['token']);
        $this->postJson('/api/register', $person(1))->assertStatus(422)->assertJsonStructure(['message']);

        $taxi = ['driver_type' => 'taxi', 'reg_no' => 'A1', 'color' => 'Red', 'car_model_id' => Models\CarModel::value('id'), 'vehicle_type_id' => Models\VehicleType::value('id')];
        $this->post('/api/driver/register', $person(2) + $taxi + ['documents' => [UploadedFile::fake()->image('a.jpg')]], ['Accept' => 'application/json'])->assertOk();
        $this->postJson('/api/login', ['email' => 'u2@example.test', 'password' => 'secret123'])->assertOk()->assertJsonPath('user.role_name', 'driver')->assertJsonPath('user.is_taxi_driver', 1)->assertJsonStructure(['vehicle' => ['car_model' => ['car_make'], 'vehicle_type']]);

        $this->postJson('/api/vendor/register', $person(3) + ['vendor_name' => 'My Shop', 'vendor_email' => 's@example.test', 'vendor_phone' => '1', 'vendor_type_id' => $this->type('food')])->assertOk();
        $this->postJson('/api/login', ['email' => 'u3@example.test', 'password' => 'secret123'])->assertOk()->assertJsonPath('user.role_name', 'manager')->assertJsonPath('vendor.name', 'My Shop');

        $this->postJson('/api/login', ['email' => 'u3@example.test', 'password' => 'wrong'])->assertStatus(401);

        Models\Setting::where('key', 'auto_approve_partners')->first()->update(['value' => '0']);
        $this->postJson('/api/driver/register', $person(4))->assertOk();
        $this->postJson('/api/login', ['email' => 'u4@example.test', 'password' => 'secret123'])->assertStatus(401);
    }

    public function test_food_order_prices_are_worked_out_on_the_server_and_everyone_is_paid(): void
    {
        $address = $this->address();
        $large = Models\Option::where('name', 'Large')->first();
        $pizza = $large->optionGroup->product->name;
        $cart = $this->cart($pizza, 2, [$large->id]) + ['delivery_address_id' => $address, 'payment_method_id' => $this->method('cash'), 'coupon_code' => 'WELCOME10', 'tip' => '1', 'total' => 0.01];
        $s = $this->postJson('/api/general/order/summary', $cart)->assertOk()->json();
        $sub = 2 * ($large->optionGroup->product->sellPrice() + 4);
        $this->assertEqualsWithDelta($sub, $s['sub_total'], 0.001);
        $this->assertEqualsWithDelta($sub * 0.1, $s['discount'], 0.01);

        $this->postJson('/api/orders', $cart)->assertOk()->assertJsonPath('link', '');
        $o = Models\Order::latest('id')->first();
        $this->assertEqualsWithDelta($s['total_with_tip'], $o->total, 0.001);
        $this->assertSame(98, Models\Product::where('name', $pizza)->value('available_qty'));

        // Another customer can neither see nor change it.
        $this->postJson('/api/register', ['name' => 'X', 'email' => 'x@example.test', 'phone' => '+1999', 'password' => 'secret123'])->assertOk();
        $this->as('x@example.test')->getJson("/api/orders/{$o->id}")->assertStatus(404);
        $this->patchJson("/api/orders/{$o->id}", ['status' => 'cancelled'])->assertStatus(404);
        $this->as('vendor.grocery@superapp.test')->patchJson("/api/orders/{$o->id}", ['status' => 'preparing'])->assertStatus(404);

        $this->as('customer@superapp.test')->patchJson("/api/orders/{$o->id}", ['status' => 'delivered'])->assertStatus(403);
        $this->as('vendor@superapp.test')->getJson('/api/orders')->assertOk()->assertJsonPath('data.0.id', $o->id)->assertJsonPath('data.0.verification_code', '');
        $this->patchJson("/api/orders/{$o->id}", ['status' => 'preparing'])->assertOk();
        $this->patchJson("/api/orders/{$o->id}", ['status' => 'ready'])->assertOk();

        $this->as('driver@gmail.com')->getJson('/api/live/me')->assertOk()->assertJsonPath('data.new_order.id', $o->id);
        $this->postJson('/api/taxi/order/asignment/accept', ['order_id' => $o->id])->assertOk()->assertJsonPath('order.driver.name', 'Demo Driver');
        $this->getJson('/api/orders?type=assigned')->assertJsonPath('data.0.id', $o->id);
        $this->patchJson("/api/orders/{$o->id}", ['status' => 'enroute'])->assertOk();
        $this->post("/api/orders/{$o->id}", ['_method' => 'PUT', 'status' => 'delivered', 'proof_type' => 'photo', 'signature' => UploadedFile::fake()->image('p.jpg')], ['Accept' => 'application/json'])->assertOk()->assertJsonPath('order.payment_status', 'successful');
        $this->patchJson("/api/orders/{$o->id}", ['status' => 'delivered'])->assertOk();

        $o->refresh();
        $vendor = $o->sub_total * 0.9;
        $driver = $o->delivery_fee + 1;
        $this->assertEqualsWithDelta($vendor, Models\Earning::where('vendor_id', $o->vendor_id)->value('amount'), 0.02);
        $this->assertEqualsWithDelta($driver - $o->total, Models\Earning::where('user_id', $o->driver_id)->value('amount'), 0.02);

        $this->as('customer@superapp.test')->getJson("/api/orders/{$o->id}")->assertJsonPath('can_rate', true)->assertJsonPath('can_rate_driver', true);
        $this->postJson('/api/rating', ['order_id' => $o->id, 'vendor_id' => $o->vendor_id, 'rating' => 4])->assertOk();
        $this->postJson('/api/rating', ['order_id' => $o->id, 'driver_id' => $o->driver_id, 'rating' => 5])->assertOk();
        $this->postJson('/api/product/reviews', ['order_id' => $o->id, 'product_id' => $o->products[0]->product_id, 'rating' => 5.0, 'review' => 'Good'])->assertOk();
        $this->getJson('/api/product/review/summary?id='.$o->products[0]->product_id)->assertJsonPath('rating_summary.0.count', 1)->assertJsonCount(1, 'latest_reviews');
        $this->getJson("/api/vendor/reviews?vendor_id={$o->vendor_id}")->assertJsonPath('data.0.rating', 4);
        $this->getJson("/api/vendors/{$o->vendor_id}")->assertJsonPath('rating', 4);
        $this->getJson('/api/loyalty/point/my')->assertJsonPath('points', fn ($p) => abs($p - $o->total) < 0.01);
    }

    public function test_wallet_order_is_refunded_when_cancelled(): void
    {
        $address = $this->address();
        $cart = $this->cart('Fresh Apples 1 kg', 3) + ['delivery_address_id' => $address, 'payment_method_id' => $this->method('wallet')];
        $this->postJson('/api/orders', $cart)->assertOk();
        $o = Models\Order::latest('id')->first();
        $this->assertSame('successful', $o->payment_status);
        $this->getJson('/api/wallet/balance')->assertJsonPath('balance', fn ($b) => abs($b - (200 - $o->total)) < 0.01);
        $this->patchJson("/api/orders/{$o->id}", ['status' => 'cancelled', 'reason' => 'x'])->assertOk()->assertJsonPath('order.payment_status', 'refunded');
        $this->patchJson("/api/orders/{$o->id}", ['status' => 'cancelled'])->assertStatus(400);
        $this->getJson('/api/wallet/balance')->assertJsonPath('balance', 200);
        $this->getJson('/api/wallet/transactions')->assertJsonPath('data.0.is_credit', '1')->assertJsonPath('data.0.wallet_id', fn ($v) => is_string($v));
        $this->assertSame(100, Models\Product::where('name', 'Fresh Apples 1 kg')->value('available_qty'));

        $this->postJson('/api/orders', $this->cart('Fresh Apples 1 kg', 100) + ['delivery_address_id' => $address, 'payment_method_id' => $this->method('wallet')])->assertStatus(400);
        $this->assertSame(100, Models\Product::where('name', 'Fresh Apples 1 kg')->value('available_qty'));
        $this->postJson('/api/general/order/summary', $this->cart('Fresh Apples 1 kg') + ['delivery_address_id' => $this->address(lat: 40)])->assertStatus(400);
    }

    public function test_several_shops_service_parcel_and_prescription_orders(): void
    {
        $a = $this->address();
        $b = $this->address(lat: 31.50);
        $pay = ['delivery_address_id' => $a, 'payment_method_id' => $this->method('cash')];
        $this->postJson('/api/orders', $pay + ['data' => [$this->cart('Cotton Shirt'), $this->cart('Brown Bread')]])->assertOk();
        $this->assertSame(2, Models\Order::count());

        $s = Models\Service::where('name', 'Home Cleaning')->first();
        $in = $pay + ['type' => 'service', 'service_id' => $s->id, 'vendor_id' => $s->vendor_id, 'hours' => 3, 'pickup_date' => '2030-01-01', 'pickup_time' => '10:00:00'];
        $this->postJson('/api/service/order/summary', ['service_id' => $s->id, 'vendor_id' => $s->vendor_id, 'qty' => 3, 'delivery_address_id' => $a])->assertOk()->assertJsonPath('sub_total', 30);
        $this->postJson('/api/orders', $in)->assertOk();

        $type = Models\PackageType::where('name', 'Small box')->value('id');
        $v = $this->postJson('/api/package/order/vendors', ['package_type_id' => $type, 'vendor_type_id' => $this->type('parcel'), 'locations' => []])->assertOk()->json('vendors.0.id');
        $sum = $this->getJson("/api/package/order/summary?vendor_id={$v}&package_type_id={$type}&weight=2&stops[][id]={$a}&stops[][id]={$b}")->assertOk()->json();
        $this->postJson('/api/orders', ['type' => 'package', 'vendor_id' => $v, 'package_type_id' => $type, 'weight' => '2', 'payment_method_id' => $this->method('cash'), 'payer' => 1, 'stops' => [['stop_id' => $a, 'name' => 'A', 'phone' => '1'], ['stop_id' => $b, 'name' => 'B', 'phone' => '2']]])->assertOk();
        $o = Models\Order::latest('id')->first();
        $this->assertEqualsWithDelta($sum['total'], $o->total, 0.001);
        $this->getJson("/api/orders/{$o->id}")->assertJsonPath('recipient_name', 'B')->assertJsonCount(2, 'stops');

        $pharmacy = Models\Vendor::where('vendor_type_id', $this->type('pharmacy'))->value('id');
        $this->post('/api/orders', ['type' => 'prescription', 'vendor_id' => $pharmacy, 'delivery_address_id' => $a, 'photos' => [UploadedFile::fake()->image('rx.jpg')]], ['Accept' => 'application/json'])->assertOk();
        $this->getJson('/api/orders')->assertOk()->assertJsonCount(5, 'data')->assertJsonCount(1, 'data.0.attachments');
    }

    public function test_ride_from_booking_to_finish(): void
    {
        $this->as('customer@superapp.test')->getJson('/api/taxi/current/order')->assertOk()->assertJsonMissingPath('order');
        $list = $this->getJson('/api/vehicle/types/pricing?pickup=31.52,74.35&dropoff=31.55,74.33&country_code=PK')->assertOk()->json();
        $mini = collect($list)->firstWhere('slug', 'mini');
        $body = ['payment_method_id' => $this->method('cash'), 'vehicle_type_id' => $mini['id'], 'pickup' => ['lat' => 31.52, 'lng' => 74.35, 'address' => 'A'], 'dropoff' => ['lat' => 31.55, 'lng' => 74.33, 'address' => 'B'], 'total' => 0.01, 'tip' => ''];
        $o = $this->postJson('/api/taxi/book/order', $body)->assertOk()->json('order');
        $this->assertEqualsWithDelta($mini['total'], $o['total'], 0.001);
        $this->assertIsString($o['taxi_order']['pickup_latitude']);
        $this->postJson('/api/taxi/book/order', $body)->assertStatus(400);

        $this->as('driver@gmail.com')->postJson('/api/taxi/order/asignment/accept', ['order_id' => $o['id']])->assertStatus(400);
        $this->as('taxi@superapp.test')->getJson('/api/live/me')->assertJsonPath('data.new_order.vehicle_type_id', $mini['id'])->assertJsonPath('data.free', 1);
        $driver = $this->postJson('/api/taxi/order/asignment/accept', ['order_id' => $o['id']])->assertOk()->assertJsonPath('order.driver.name', 'Demo Taxi Driver')->json('order.driver_id');
        $this->as('customer@superapp.test')->getJson("/api/taxi/driver/info/{$driver}")->assertOk()->assertJsonStructure(['driver', 'vehicle' => ['car_model' => ['car_make']]]);
        $this->as('taxi@superapp.test')->getJson('/api/taxi/current/order')->assertJsonPath('order.id', $o['id'])->assertJsonPath('order.status', 'preparing');
        foreach (['ready', 'enroute', 'delivered'] as $s) {
            $this->patchJson("/api/orders/{$o['id']}", ['status' => $s])->assertOk()->assertJsonPath('order.status', $s);
        }
        $this->getJson('/api/earning/user')->assertJsonPath('earning.amount', fn ($x) => abs($x + $o['total'] * 0.1) < 0.02);
        $this->as('customer@superapp.test')->getJson('/api/taxi/location/history')->assertJsonPath('0.address', 'B');
        $this->getJson('/api/taxi/order/cancel/'.$o['id'])->assertStatus(400);
    }

    public function test_vendor_manages_only_their_own_shop(): void
    {
        $mine = User::where('email', 'vendor@superapp.test')->first()->vendor;
        $cat = Models\Category::where('name', 'Pizza')->value('id');
        $p = $this->as('vendor@superapp.test')->post('/api/products', ['name' => 'New Pizza', 'price' => '9', 'category_ids' => [$cat], 'is_active' => 'true', 'vendor_id' => 999, 'photos' => [UploadedFile::fake()->image('x.jpg')]], ['Accept' => 'application/json'])->assertOk()->json('product');
        $this->assertSame($mine->id, $p['vendor_id']);
        $this->getJson('/api/products?type=vendor')->assertJsonPath('data.0.name', 'New Pizza');
        $this->post("/api/products/{$p['id']}", ['_method' => 'PUT', 'price' => '10'], ['Accept' => 'application/json'])->assertOk()->assertJsonPath('product.price', 10);
        $other = Models\Product::where('vendor_id', '!=', $mine->id)->value('id');
        $this->deleteJson("/api/products/{$other}")->assertStatus(404);
        $this->deleteJson("/api/products/{$p['id']}")->assertOk();
        $this->getJson("/api/vendor/{$mine->id}/details")->assertOk()->assertJsonCount(7, 'report')->assertJsonStructure(['total_earnig', 'total_orders', 'vendor']);
        $this->getJson('/api/vendor/'.($mine->id + 1).'/details')->assertStatus(403);
        $this->postJson("/api/availability/vendor/{$mine->id}", ['is_open' => false])->assertOk()->assertJsonPath('vendor.is_open', false);
        $this->getJson('/api/users?role=driver')->assertOk()->assertJsonPath('data.0.name', 'Demo Driver');
        $this->getJson('/api/my/vendors')->assertJsonCount(1);

        $this->as('vendor.service@superapp.test')->postJson('/api/my/services', ['name' => 'Painting', 'price' => 20, 'category_id' => Models\Category::where('name', 'Repairs')->value('id'), 'duration' => 'hour'])->assertOk();
        $this->getJson('/api/my/services?page=1')->assertJsonPath('data.0.name', 'Painting');
        $prices = $this->as('vendor.parcel@superapp.test')->getJson('/api/vendor/package/pricing')->assertJsonCount(3, 'data')->json('data');
        // The store app reads these on signing in; one of them missing and nobody gets in.
        $shop = User::where('email', 'vendor.parcel@superapp.test')->value('vendor_id');
        foreach ([...$prices, ...$this->getJson("/api/vendor/{$shop}/details")->assertOk()->json('vendor.package_types_pricing')] as $row) {
            foreach (['vendor_id', 'is_active', 'package_type_id', 'max_booking_days', 'base_price', 'size_price', 'price_per_kg', 'distance_price', 'price_per_km'] as $key) {
                $this->assertIsNumeric($row[$key], $key);
            }
            $this->assertNotEmpty($row['package_type']['name']);
        }
        // The form of the app: three amounts and ticks.
        $form = ['package_type_id' => $prices[0]['package_type_id'], 'max_booking_days' => '7', 'base_price' => '5', 'size_price' => '3', 'distance_price' => '2', 'price_per_kg' => false, 'price_per_km' => false, 'auto_assignment' => false, 'field_required' => true, 'is_active' => true];
        $this->patchJson("/api/vendor/package/pricing/{$prices[0]['id']}", $form)->assertOk()->assertJsonPath('data.price_per_kg', 0)->assertJsonPath('data.base_price', fn ($x) => (float) $x === 5.0);
        $fee = fn () => app(\App\Services\Pricing::class)->package(Models\Vendor::find($shop), Models\PackageType::find($form['package_type_id']), collect([$here = new Models\DeliveryAddress(['latitude' => 31.52, 'longitude' => 74.35]), $here]), 4, User::find(1), null);
        $this->assertSame([8.0, 2.0], [$fee()['package_type_fee'], $fee()['delivery_fee']]);
        $this->patchJson("/api/vendor/package/pricing/{$prices[0]['id']}", ['price_per_kg' => true, 'price_per_km' => true] + $form)->assertOk();
        $this->assertSame([17.0, 0.0], [$fee()['package_type_fee'], $fee()['delivery_fee']]);
        $this->as('customer@superapp.test')->getJson('/api/my/vendors')->assertStatus(403);
        $this->as('customer@superapp.test')->getJson('/api/products?type=vendor')->assertStatus(403);
    }

    public function test_account_wallet_payout_and_password(): void
    {
        $this->as('customer@superapp.test')->getJson('/api/my/profile')->assertOk()->assertJsonPath('balance', 200);
        $this->post('/api/profile/update', ['_method' => 'PUT', 'name' => 'New Name', 'photo' => UploadedFile::fake()->image('me.jpg')], ['Accept' => 'application/json'])->assertOk()->assertJsonPath('user.name', 'New Name');
        $to = $this->getJson('/api/wallet/address/search?keyword=driver@gmail.com')->assertJsonCount(1, 'users')->json('users.0.wallet_address');
        $this->postJson('/api/wallet/address/transfer', ['wallet_address' => $to, 'amount' => 50, 'password' => 'bad'])->assertStatus(400);
        $this->postJson('/api/wallet/address/transfer', ['wallet_address' => $to, 'amount' => 500, 'password' => '12345678'])->assertStatus(400);
        $this->postJson('/api/wallet/address/transfer', ['wallet_address' => $to, 'amount' => 50, 'password' => '12345678'])->assertOk();
        $this->getJson('/api/wallet/balance')->assertJsonPath('balance', 150);
        $p = Models\Product::value('id');
        $this->postJson('/api/favourites', ['product_id' => $p])->assertOk();
        $this->getJson('/api/favourites')->assertJsonPath('0.product.id', $p)->assertJsonPath('0.product.is_favourite', true);
        $this->postJson('/api/profile/password/update', ['_method' => 'PUT', 'password' => '12345678', 'new_password' => 'abcdef12', 'new_password_confirmation' => 'abcdef12'])->assertOk();

        $driver = User::where('email', 'driver@gmail.com')->first();
        Models\Earning::create(['user_id' => $driver->id, 'amount' => 30]);
        $acc = $this->as('driver@gmail.com')->postJson('/api/payment/accounts', ['name' => 'Bank', 'number' => '123', 'is_active' => true])->assertOk()->json('data.id');
        $this->postJson('/api/payouts/request', ['amount' => 31, 'payment_account_id' => $acc])->assertStatus(400);
        $this->postJson('/api/payouts/request', ['amount' => 30, 'payment_account_id' => $acc])->assertOk();
        $this->getJson('/api/earning/user')->assertJsonPath('earning.amount', 0);

        $this->as('customer@superapp.test')->postJson('/api/account/delete', ['_method' => 'DELETE', 'password' => 'abcdef12', 'reason' => 'x'])->assertOk();
        $this->postJson('/api/login', ['email' => 'customer@superapp.test', 'password' => 'abcdef12'])->assertStatus(401);
        $this->getJson('/api/external/redirect?endpoint='.urlencode('http://127.0.0.1/secret'))->assertStatus(400);
    }
}
