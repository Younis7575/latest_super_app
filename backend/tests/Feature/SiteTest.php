<?php

namespace Tests\Feature;

use App\Filament\Resources\ContactMessageResource\Pages\ManageContactMessages;
use App\Filament\Resources\PageResource\Pages\ManagePages;
use App\Models;
use App\Models\User;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Livewire\Livewire;
use Tests\TestCase;

/** The public website: looking around, the basket, ordering, and the contact form that the app uses too. */
class SiteTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        cache()->flush();
        Http::preventStrayRequests();
    }

    private function customer(): User
    {
        return User::where('email', 'customer@superapp.test')->firstOrFail();
    }

    private function in(): static
    {
        return $this->actingAs($this->customer(), 'site');
    }

    private function shopWith(string $type): Models\Vendor
    {
        return Models\Vendor::active()->whereHas('vendorType', fn ($q) => $q->where('slug', $type))->has($type === 'service' ? 'services' : 'products')->firstOrFail();
    }

    private function address(User $u, Models\Vendor $near): int
    {
        return Models\DeliveryAddress::create(['user_id' => $u->id, 'name' => 'Home', 'address' => 'Street 1', 'latitude' => $near->latitude + 0.02, 'longitude' => $near->longitude])->id;
    }

    public function test_every_public_page_opens(): void
    {
        $this->get('/')->assertOk()->assertSee('Order here')->assertSee('Mall');
        foreach (Models\VendorType::pluck('slug') as $slug) {
            $this->get("/apps/{$slug}")->assertOk();
        }
        foreach (Models\Vendor::active()->with('vendorType')->get() as $v) {
            $this->get("/shops/{$v->id}")->assertStatus($v->vendorType->slug === 'parcel' ? 404 : 200);
        }
        foreach (['shops', 'shops?type=food', 'search', 'search?q=a%25', 'faq', 'about', 'privacy', 'terms', 'contact', 'support', 'cart', 'login', 'signup', 'register',
            'products/'.Models\Product::active()->value('id'), 'services/'.Models\Service::active()->value('id'), 'preview/share/product/'.Models\Product::active()->value('id')] as $p) {
            $this->get("/{$p}")->assertOk();
        }
        $this->get('/nothing-here')->assertNotFound()->assertSee('This page does not exist');
        foreach (['account', 'orders', 'checkout/1'] as $p) {
            $this->get("/{$p}")->assertRedirect('/login');
        }
        $hidden = Models\Product::active()->first();
        $hidden->update(['is_active' => false]);
        $this->get("/products/{$hidden->id}")->assertNotFound();
    }

    public function test_signing_in_is_only_for_customers_and_stays_out_of_the_admin_panel(): void
    {
        $make = fn (string $role) => User::create(['name' => 'X', 'email' => "{$role}@x.test", 'phone' => $role, 'password' => 'secret-1', 'role' => $role]);
        $make('client');
        $make('admin');
        $make('driver');
        $this->postJson('/login', ['email' => 'client@x.test', 'password' => 'wrong'])->assertStatus(400);
        $this->postJson('/login', ['email' => 'admin@x.test', 'password' => 'secret-1'])->assertStatus(400);
        $this->postJson('/login', ['email' => 'driver@x.test', 'password' => 'secret-1'])->assertStatus(400);
        $this->assertGuest('site');
        $this->get('/orders');
        $this->postJson('/login', ['email' => 'client@x.test', 'password' => 'secret-1'])->assertOk()->assertJson(['redirect' => url('orders')]);
        $this->assertAuthenticated('site');
        $this->assertGuest('web');
        $this->get('/account')->assertOk()->assertSee('client@x.test');
        $this->app['auth']->shouldUse('web');
        $this->get('/admin')->assertRedirect('/admin/login');
        $this->post('/logout')->assertRedirect('/');
        $this->assertGuest('site');

        $this->postJson('/signup', ['name' => 'New', 'email' => 'New@x.test', 'phone' => '+923001112223', 'password' => 'secret-2'])->assertOk();
        $this->assertAuthenticated('site');
        $this->assertSame(0, User::where('email', 'new@x.test')->first()->tokens()->count());
    }

    public function test_basket_and_order(): void
    {
        $shop = $this->shopWith('food');
        $product = $shop->products()->where('is_active', true)->whereHas('optionGroups', fn ($q) => $q->where('required', true))->with('optionGroups.options')->firstOrFail();
        $size = $product->optionGroups->firstWhere('required', true);
        $option = $size->options->sortByDesc('price')->first();

        $this->postJson('/cart', ['product_id' => $product->id, 'qty' => 1])->assertStatus(400)->assertJson(['message' => "Please choose: {$size->name}"]);
        $this->postJson('/cart', ['product_id' => $product->id, 'qty' => 1, 'options' => $size->options->pluck('id')->all()])->assertStatus(400);
        $this->postJson('/cart', ['product_id' => $product->id, 'qty' => 0, 'options' => [$option->id]])->assertStatus(422);
        $this->postJson('/cart', ['product_id' => $product->id, 'qty' => 1, 'options' => [$option->id]])->assertOk()->assertJson(['count' => 1]);
        $this->postJson('/cart', ['product_id' => $product->id, 'qty' => 2, 'options' => [$option->id]])->assertOk()->assertJson(['count' => 3]);
        $key = "{$product->id}-{$option->id}";
        $this->putJson('/cart', ['shop' => $shop->id, 'key' => $key, 'qty' => 2])->assertOk();
        $this->get('/cart')->assertOk()->assertSee($product->name)->assertSee($option->name);
        $this->get("/checkout/{$shop->id}")->assertRedirect('/login');

        $u = $this->customer();
        $home = $this->address($u, $shop);
        $cash = Models\PaymentMethod::where('is_cash', true)->value('id');
        $this->in()->get("/checkout/{$shop->id}")->assertOk()->assertSee('Place order');
        $bill = $this->postJson("/checkout/{$shop->id}/summary", ['how' => 'delivery', 'delivery_address_id' => $home])->assertOk()->json();

        // No address, somebody else's address, a foreign basket in the request.
        $url = "/checkout/{$shop->id}";
        $this->postJson($url, ['how' => 'delivery', 'payment_method_id' => $cash])->assertStatus(400);
        $other = $this->address(User::create(['name' => 'O', 'email' => 'o@x.test', 'password' => 'secret-1', 'role' => 'client']), $shop);
        $this->postJson($url, ['how' => 'delivery', 'delivery_address_id' => $other, 'payment_method_id' => $cash])->assertStatus(400);
        $before = Models\Order::count();
        $go = $this->postJson($url, ['how' => 'delivery', 'delivery_address_id' => $home, 'payment_method_id' => $cash, 'note' => 'Ring twice', 'products' => [], 'data' => [['vendor_id' => 999]], 'total' => 0])->assertOk()->json('redirect');
        $this->assertSame($before + 1, Models\Order::count());
        $o = Models\Order::latest('id')->first();
        $this->assertStringEndsWith("/orders/{$o->id}?new=1", $go);
        $this->assertEqualsWithDelta(2 * ($product->sellPrice() * $product->plus_option + $option->price), $o->sub_total, 0.01);
        $this->assertSame($bill['total'], \App\Support\Site::money($o->total));
        $this->assertGreaterThan(0, $o->delivery_fee);
        $this->assertSame([$u->id, 'pending', 'Ring twice'], [$o->user_id, $o->status, $o->note]);
        $this->assertSame($option->name, $o->products->first()->options);
        $this->get("/orders/{$o->id}")->assertOk()->assertSee($o->code);
        $this->get('/orders')->assertOk()->assertSee($shop->name);
        $this->get($url)->assertRedirect('/cart');

        // Nobody else sees it; its owner can cancel it.
        $this->actingAs(User::where('email', 'o@x.test')->first(), 'site')->get("/orders/{$o->id}")->assertNotFound();
        $this->postJson("/orders/{$o->id}/cancel")->assertNotFound();
        $this->in()->postJson("/orders/{$o->id}/cancel")->assertOk();
        $this->assertSame('cancelled', $o->fresh()->status);
    }

    public function test_wallet_pickup_and_things_that_went_away(): void
    {
        $shop = $this->shopWith('commerce');
        $shop->update(['pickup' => true]);
        $product = $shop->products()->where('is_active', true)->whereDoesntHave('optionGroups')->firstOrFail();
        $product->update(['available_qty' => 3]);
        $u = $this->customer();
        app(\App\Services\WalletService::class)->credit($u, 5000, 'Test');
        $had = $u->wallet()->value('balance');
        $this->in()->postJson('/cart', ['product_id' => $product->id, 'qty' => 4])->assertStatus(400);
        $this->postJson('/cart', ['product_id' => $product->id, 'qty' => 2])->assertOk();
        $wallet = Models\PaymentMethod::where('slug', 'wallet')->value('id');
        $this->postJson("/checkout/{$shop->id}", ['how' => 'pickup', 'payment_method_id' => $wallet])->assertOk();
        $o = Models\Order::latest('id')->first();
        $this->assertSame(['successful', null], [$o->payment_status, $o->delivery_address_id]);
        $this->assertEqualsWithDelta($had - $o->total, $u->wallet()->value('balance'), 0.01);
        $this->assertSame(1, $product->fresh()->available_qty);

        $this->postJson('/cart', ['product_id' => $product->id, 'qty' => 1])->assertOk();
        $product->update(['is_active' => false]);
        $this->get('/cart')->assertOk()->assertSee('Your basket is empty');
    }

    public function test_booking_a_service(): void
    {
        $s = Models\Service::active()->where('location', true)->where('duration', 'hour')->whereDoesntHave('optionGroups', fn ($q) => $q->where('required', true))->firstOrFail();
        $this->get("/services/{$s->id}")->assertOk()->assertSee('Sign in to book');
        $this->postJson("/services/{$s->id}")->assertUnauthorized();
        $home = $this->address($this->customer(), $s->vendor);
        $send = ['hours' => 3, 'delivery_address_id' => $home, 'payment_method_id' => Models\PaymentMethod::where('is_cash', true)->value('id'), 'pickup_time' => '10:30'];
        $this->in()->get("/services/{$s->id}")->assertOk()->assertSee('Book now');
        $this->postJson("/services/{$s->id}/summary", $send)->assertOk()->assertJsonStructure(['rows', 'total']);
        $this->postJson("/services/{$s->id}", $send)->assertStatus(422);
        $this->postJson("/services/{$s->id}", $send + ['pickup_date' => now()->subDay()->toDateString()])->assertStatus(422);
        $this->postJson("/services/{$s->id}", $send + ['pickup_date' => now()->addDay()->toDateString()])->assertOk();
        $o = Models\Order::latest('id')->first();
        $this->assertEqualsWithDelta($s->sellPrice() * 3, $o->sub_total, 0.01);
        $this->assertSame(['service', 3], [$o->type, $o->orderService->hours]);
        $this->get("/orders/{$o->id}")->assertOk()->assertSee($s->name);
    }

    public function test_messages_reach_the_admin_panel(): void
    {
        $lawyer = User::where('type', 'lawyer')->firstOrFail();
        $this->postJson('/api/contactus', ['message' => 'Hello there'])->assertStatus(422);
        $this->withToken($lawyer->createToken('t')->plainTextToken)->postJson('/api/contactus', ['message' => 'I need help', 'source' => 'lawyer', 'user_id' => 1])->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withoutToken()->postJson('/contact', ['message' => 'From the website', 'name' => 'Visitor', 'email' => 'v@x.test'])->assertOk();
        $this->postJson('/contact', ['message' => 'Buy now', 'name' => 'Robot', 'email' => 'r@x.test', 'homepage' => 'http://x.test'])->assertOk();
        $this->assertSame([['lawyer', $lawyer->id], ['website', null]], Models\ContactMessage::orderBy('id')->get()->map(fn ($m) => [$m->source, $m->user_id])->all());

        $this->actingAs(User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'secret-1', 'role' => 'admin'])->fresh(), 'web');
        Livewire::test(ManageContactMessages::class)->assertCanSeeTableRecords(Models\ContactMessage::all())->mountAction(TestAction::make('view')->table(Models\ContactMessage::first()))->assertHasNoErrors();
    }

    public function test_legal_drafts_wait_for_the_owner(): void
    {
        $this->get('/privacy')->assertSee('We are still writing this page')->assertDontSee('What we collect');
        $this->actingAs(User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'secret-1', 'role' => 'admin'])->fresh(), 'web');
        $page = Models\Page::where('slug', 'privacy')->first();
        Livewire::test(ManagePages::class)->callAction(TestAction::make('publish')->table($page));
        $this->assertNull($page->fresh()->draft);
        foreach (['/privacy', '/privacy/policy'] as $p) {
            $this->get($p)->assertOk()->assertSee('What we collect');
        }
        $this->get('/terms')->assertSee('We are still writing this page');
    }
}
