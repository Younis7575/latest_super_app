<?php

namespace Tests\Feature\Apps;

use App\Filament\Resources\HubAppResource\Pages\ManageHubApps;
use App\Filament\Resources\HubEntryResource\Pages\ManageHubOrders;
use App\Filament\Resources\HubItemResource\Pages\ManageHubEntries;
use App\Models\HubApp;
use App\Models\HubEntry;
use App\Models\HubItem;
use App\Models\User;
use App\Services\WalletService;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Livewire\Livewire;
use Tests\TestCase;

class HubTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    private User $u;

    private User $seller;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        Storage::fake('local');
        $this->u = User::where('email', 'customer@superapp.test')->first();
        $this->seller = User::where('email', 'seller@superapp.test')->first();
        app(WalletService::class)->credit($this->u, 5000, 'test');
    }

    private function someone(): User
    {
        return User::create(['name' => 'Other', 'email' => uniqid().'@x.test', 'password' => 'password', 'role' => 'client']);
    }

    private function as(User $u): static
    {
        Sanctum::actingAs($u->fresh());

        return $this;
    }

    private function join(string $slug, ?User $u = null, array $more = []): static
    {
        $this->as($u ?? $this->u)->postJson("/api/hub/$slug/join", ['name' => 'N', 'phone' => '0300'] + $more)->assertOk();

        return $this;
    }

    private function item(string $slug, string $title): HubItem
    {
        return HubItem::where('title', $title)->whereHas('app.vendorType', fn ($q) => $q->where('slug', $slug))->firstOrFail();
    }

    private function money(User $u): float
    {
        return (float) $u->wallet->fresh()->balance;
    }

    public function test_all_36_apps_open_and_need_registration(): void
    {
        $slugs = array_keys(require database_path('seeders/data/hub.php'));
        $this->assertCount(36, $slugs);
        $looks = [];
        foreach ($slugs as $s) {
            $d = $this->getJson("/api/hub/$s")->assertOk()->json();
            $this->getJson("/api/hub/$s/items")->assertOk();
            $looks[] = $d['color'].$d['accent'];
            $this->assertFileExists(database_path("seeders/art/app-$s.png"));
        }
        $this->assertCount(36, array_unique($looks));
        foreach (HubItem::all() as $i) {
            $this->assertFileExists(database_path('seeders/art/'.basename($i->photo)));
        }
        $this->postJson('/api/hub/flights/orders')->assertUnauthorized();
        $this->as($this->u)->postJson('/api/hub/flights/orders')->assertForbidden();
        $this->join('flights')->getJson('/api/hub/flights')->assertJsonPath('member.name', 'N');
    }

    public function test_grocery_order_takes_stock_and_money_and_gives_both_back(): void
    {
        $i = $this->item('grocery_shop', 'Red apples');
        $before = $this->money($this->u);
        $o = ['lines' => [['item_id' => $i->id, 'qty' => 5]], 'address' => 'Street 1', 'date' => now()->addDay()->toDateString(), 'time' => '10:00', 'pay' => 'wallet'];
        $this->join('grocery_shop')->postJson('/api/hub/grocery_shop/orders', ['lines' => [['item_id' => $i->id, 'qty' => 1]]] + $o)->assertStatus(422);
        $e = $this->postJson('/api/hub/grocery_shop/orders', $o)->assertOk()->assertJsonPath('data.amount', 14)->json('data');
        $this->assertSame(75, $i->fresh()->stock);
        $this->assertEquals($before - 14, $this->money($this->u));
        $this->postJson("/api/hub/grocery_shop/orders/{$e['id']}", ['status' => 'cancelled'])->assertOk()->assertJsonPath('data.settled', 'refunded');
        $this->postJson("/api/hub/grocery_shop/orders/{$e['id']}", ['status' => 'cancelled'])->assertStatus(409);
        $this->assertSame(80, $i->fresh()->stock);
        $this->assertEquals($before, $this->money($this->u));
        $this->postJson('/api/hub/grocery_shop/orders', ['lines' => [['item_id' => $i->id, 'qty' => 50], ['item_id' => $i->id, 'qty' => 50]]] + $o)->assertStatus(409);
    }

    public function test_fashion_needs_a_size_and_pharmacy_a_prescription(): void
    {
        $i = $this->item('fashion', 'Oxford shirt');
        $o = ['address' => 'x', 'pay' => 'cash'];
        $this->join('fashion')->postJson('/api/hub/fashion/orders', $o + ['lines' => [['item_id' => $i->id, 'qty' => 1]]])->assertStatus(422);
        $this->postJson('/api/hub/fashion/orders', $o + ['lines' => [['item_id' => $i->id, 'qty' => 1, 'options' => ['sizes' => 'M', 'colours' => 'Blue']]]])->assertOk()->assertJsonPath('data.paid', false)->assertJsonPath('data.data.lines.0.options.sizes', 'M');
        $rx = $this->item('pharmacy_store', 'Amoxicillin 500 mg');
        $o['lines'] = [['item_id' => $rx->id, 'qty' => 1]];
        $this->join('pharmacy_store')->postJson('/api/hub/pharmacy_store/orders', $o)->assertStatus(422);
        $id = $this->postJson('/api/hub/pharmacy_store/orders', $o + ['photo' => UploadedFile::fake()->image('rx.jpg')])->assertOk()->json('data.id');
        $this->get("/api/hub/pharmacy_store/files/$id")->assertOk();
        $this->as($this->seller)->getJson("/api/hub/pharmacy_store/files/$id")->assertNotFound();
    }

    public function test_deals_can_be_claimed_once(): void
    {
        $i = $this->item('deals', 'Two burgers for one');
        $this->join('deals')->postJson('/api/hub/deals/orders', ['item_id' => $i->id])->assertOk()->assertJsonPath('data.amount', 1);
        $this->postJson('/api/hub/deals/orders', ['item_id' => $i->id])->assertStatus(409);
        $this->assertSame(49, $i->fresh()->stock);
    }

    public function test_auction_holds_the_top_bid_and_pays_the_seller_on_receipt(): void
    {
        $i = $this->item('auctions', 'Vintage pocket watch');
        $two = $this->someone();
        app(WalletService::class)->credit($two, 500, 't');
        $start = $this->money($this->u);
        $this->join('auctions')->postJson('/api/hub/auctions/orders', ['item_id' => $i->id, 'amount' => 39])->assertStatus(422);
        $this->postJson('/api/hub/auctions/orders', ['item_id' => $i->id, 'amount' => 40])->assertOk();
        $this->join('auctions', $two)->postJson('/api/hub/auctions/orders', ['item_id' => $i->id, 'amount' => 44])->assertStatus(422);
        $this->postJson('/api/hub/auctions/orders', ['item_id' => $i->id, 'amount' => 50])->assertOk();
        $this->assertEquals($start, $this->money($this->u));
        $this->assertEquals(450, $this->money($two));
        $this->join('auctions', $this->seller)->postJson('/api/hub/auctions/orders', ['item_id' => $i->id, 'amount' => 60])->assertStatus(400);
        $this->travel(4)->days();
        $id = $this->as($two)->getJson('/api/hub/auctions/orders')->assertJsonPath('data.0.status', 'confirmed')->json('data.0.id');
        $this->postJson('/api/hub/auctions/orders', ['item_id' => $i->id, 'amount' => 99])->assertStatus(409);
        $this->as($this->seller)->postJson("/api/hub/auctions/orders/$id", ['status' => 'done'])->assertStatus(409);
        $this->postJson("/api/hub/auctions/orders/$id", ['status' => 'active'])->assertOk();
        $this->as($two)->postJson("/api/hub/auctions/orders/$id", ['status' => 'received'])->assertOk();
        $this->assertEquals(50, $this->money($this->seller));
    }

    public function test_users_sell_second_hand_and_choose_an_offer(): void
    {
        $this->join('second_hand');
        $id = $this->postJson('/api/hub/second_hand/items', ['title' => 'Lamp', 'price' => 9, 'meta' => ['condition' => 'Good', 'hack' => 'x'], 'is_active' => 1])->assertOk()->assertJsonMissing(['hack' => 'x'])->json('data.id');
        $this->join('second_hand', $this->seller)->postJson('/api/hub/second_hand/orders', ['item_id' => $id, 'amount' => 7])->assertOk();
        $this->postJson("/api/hub/second_hand/items/$id", ['title' => 'Mine', 'price' => 1])->assertNotFound();
        $sale = $this->as($this->u)->getJson('/api/hub/second_hand/orders?sales=1')->assertJsonPath('data.0.amount', 7)->json('data.0.id');
        $this->postJson("/api/hub/second_hand/orders/$sale", ['status' => 'confirmed'])->assertOk();
        $this->assertSame('sold', HubItem::find($id)->status);
        $this->getJson('/api/hub/second_hand/items?q=Lamp')->assertJsonCount(0, 'data');
        $this->getJson('/api/hub/second_hand/items?mine=1')->assertJsonCount(1, 'data');
    }

    public function test_sellers_register_and_office_can_check_them_first(): void
    {
        $new = ['title' => 'Cake', 'price' => 5];
        $this->join('grocery_shop')->postJson('/api/hub/grocery_shop/items', $new)->assertForbidden();
        $this->postJson('/api/hub/grocery_shop/join', ['name' => 'N', 'phone' => '1', 'as_partner' => true])->assertStatus(422);
        $app = HubApp::whereHas('vendorType', fn ($q) => $q->where('slug', 'grocery_shop'))->first();
        $app->update(['config' => ['auto_approve' => false] + $app->config]);
        $this->join('grocery_shop', null, ['as_partner' => true, 'business' => 'B'])->postJson('/api/hub/grocery_shop/items', $new)->assertForbidden();
        $app->members()->where('user_id', $this->u->id)->update(['partner' => 'approved']);
        $this->postJson('/api/hub/grocery_shop/items', $new)->assertOk();
    }

    public function test_courier_price_comes_from_the_server(): void
    {
        $way = ['weight' => 5, 'from_lat' => 31.52, 'from_lng' => 74.35, 'to_lat' => 31.55, 'to_lng' => 74.35];
        $q = $this->postJson('/api/hub/courier/quote', $way)->assertOk()->assertJsonCount(4, 'data')->json('data.0');
        $this->postJson('/api/hub/courier/quote', ['weight' => 30] + $way)->assertJsonCount(2, 'data');
        $this->join('courier')->postJson('/api/hub/courier/orders', $way + ['item_id' => $q['item']['id'], 'receiver' => 'R', 'phone' => '1', 'from' => 'A', 'to' => 'B', 'amount' => 1])->assertOk()->assertJsonPath('data.amount', $q['price']);
    }

    public function test_hotel_rooms_run_out_only_on_full_days(): void
    {
        $i = $this->item('hotel', 'Family suite');
        $d = fn ($n) => now()->addDays($n)->toDateString();
        $b = fn ($a, $z, $q = 1) => ['item_id' => $i->id, 'date' => $d($a), 'end' => $d($z), 'qty' => $q, 'guests' => 4, 'pay' => 'cash'];
        $this->join('hotel')->postJson('/api/hub/hotel/orders', $b(5, 7, 2) + ['extras' => ['breakfast']])->assertOk()->assertJsonPath('data.amount', 364);
        $this->postJson('/api/hub/hotel/orders', $b(6, 8))->assertStatus(409);
        $this->postJson('/api/hub/hotel/orders', $b(7, 9, 2))->assertOk();
        $this->postJson('/api/hub/hotel/orders', $b(3, 5, 2))->assertOk();
        $this->postJson('/api/hub/hotel/orders', $b(9, 9))->assertStatus(422);
    }

    public function test_parking_and_charging_by_the_hour(): void
    {
        $i = $this->item('ev_charging', 'Hotel garage');
        $o = ['item_id' => $i->id, 'date' => now()->addDay()->toDateString(), 'time' => '10:00', 'hours' => 2, 'reference' => 'LEA 1'];
        $this->join('ev_charging')->postJson('/api/hub/ev_charging/orders', $o)->assertOk()->assertJsonPath('data.amount', 9.68)->assertJsonPath('data.data.kwh', 44);
        $this->postJson('/api/hub/ev_charging/orders', $o)->assertOk();
        $this->postJson('/api/hub/ev_charging/orders', ['time' => '11:00'] + $o)->assertStatus(409);
        $this->postJson('/api/hub/ev_charging/orders', ['time' => '12:00'] + $o)->assertOk();
        $this->postJson('/api/hub/ev_charging/orders', ['date' => now()->subDay()->toDateString()] + $o)->assertStatus(422);
    }

    public function test_appointments_and_home_visits_use_free_times(): void
    {
        $i = $this->item('home_services', 'AC service');
        $day = now()->addDays(2)->toDateString();
        $o = ['item_id' => $i->id, 'date' => $day, 'time' => '10:00', 'address' => 'A', 'pay' => 'cash'];
        $this->join('home_services')->postJson('/api/hub/home_services/orders', ['time' => '10:20'] + $o)->assertStatus(422);
        $this->postJson('/api/hub/home_services/orders', $o)->assertOk();
        $this->postJson('/api/hub/home_services/orders', $o)->assertStatus(409);
        $slots = collect($this->getJson("/api/hub/home_services/items/{$i->id}/slots?date=$day")->assertOk()->json('data'))->pluck('left', 'time');
        $this->assertSame([0, 1], [$slots['10:00'], $slots['11:00']]);
        $h = $this->item('real_estate', 'Corner villa');
        $this->join('real_estate')->postJson('/api/hub/real_estate/orders', ['item_id' => $h->id, 'date' => $day, 'time' => '12:00'])->assertOk()->assertJsonPath('data.amount', 0);
    }

    public function test_flight_seats_tours_and_events(): void
    {
        $i = $this->item('flights', 'Lahore to Karachi');
        $o = fn ($s) => ['item_id' => $i->id, 'people' => array_fill(0, count($s), 'P'), 'seats' => $s];
        $this->join('flights')->postJson('/api/hub/flights/orders', $o(['1A', '1B']))->assertOk()->assertJsonPath('data.amount', 110);
        $this->postJson('/api/hub/flights/orders', $o(['1B']))->assertStatus(409);
        $this->postJson('/api/hub/flights/orders', $o(['99Z']))->assertStatus(422);
        $this->assertTrue($this->getJson("/api/hub/flights/items/{$i->id}")->assertJsonPath('left', 34)->json('seats.1.taken'));
        $t = $this->item('tours', 'Paragliding');
        $day = now()->addDays(3)->toDateString();
        $this->join('tours')->postJson('/api/hub/tours/orders', ['item_id' => $t->id, 'date' => $day, 'people' => ['a', 'b', 'c', 'd', 'e']])->assertOk();
        $this->postJson('/api/hub/tours/orders', ['item_id' => $t->id, 'date' => $day, 'people' => ['a', 'b']])->assertStatus(409);
        $e = $this->item('events', 'Sufi night');
        $id = $this->join('events')->postJson('/api/hub/events/orders', ['item_id' => $e->id, 'people' => ['a']])->assertOk()->json('data.id');
        $this->as($this->seller)->postJson("/api/hub/events/orders/$id", ['status' => 'done'])->assertStatus(409);
        $this->travel(10)->days();
        $this->postJson("/api/hub/events/orders/$id", ['status' => 'done'])->assertOk();
        $this->assertEquals(8, $this->money($this->seller));
    }

    public function test_jobs_and_courses(): void
    {
        $j = $this->item('jobs', 'Flutter developer');
        $o = ['item_id' => $j->id, 'note' => 'Hi', 'phone' => '1'];
        $id = $this->join('jobs')->postJson('/api/hub/jobs/orders', $o + ['photo' => UploadedFile::fake()->create('cv.pdf', 50, 'application/pdf')])->assertOk()->json('data.id');
        $this->postJson('/api/hub/jobs/orders', $o)->assertStatus(409);
        $this->as($this->seller)->get("/api/hub/jobs/files/$id")->assertOk();
        $c = $this->item('courses', 'Colour basics');
        $id = $this->join('courses')->postJson('/api/hub/courses/orders', ['item_id' => $c->id])->assertOk()->json('data.id');
        foreach ([0, 1, 1] as $n) {
            $this->postJson("/api/hub/courses/lessons/$id", ['lesson' => $n])->assertOk()->assertJsonPath('data.status', 'active');
        }
        $this->postJson("/api/hub/courses/lessons/$id", ['lesson' => 9])->assertStatus(422);
        $this->postJson("/api/hub/courses/lessons/$id", ['lesson' => 2])->assertJsonPath('data.status', 'done');
        $this->postJson("/api/hub/courses/items/{$c->id}/review", ['stars' => 5])->assertOk();
        $this->as($this->seller)->postJson("/api/hub/courses/items/{$c->id}/review", ['stars' => 1])->assertForbidden();
    }

    public function test_money_apps(): void
    {
        $b = $this->money($this->u);
        $p = $this->item('bills', 'Water');
        $this->join('bills')->postJson('/api/hub/bills/orders', ['item_id' => $p->id, 'reference' => '123', 'amount' => 20])->assertStatus(422);
        $bill = $this->postJson('/api/hub/bills/orders', ['item_id' => $p->id, 'reference' => '12345678', 'amount' => 20])->assertOk()->json('data.id');
        $t = ['to' => 'seller@superapp.test', 'amount' => 30, 'password' => 'wrong'];
        $this->join('money_transfer')->postJson('/api/hub/money_transfer/orders', $t)->assertStatus(400);
        $this->postJson('/api/hub/money_transfer/orders', ['password' => '12345678'] + $t)->assertOk();
        $this->assertEquals([$b - 50, 30], [$this->money($this->u), $this->money($this->seller)]);
        $this->postJson('/api/hub/money_transfer/orders', ['password' => '12345678', 'amount' => 99999] + $t)->assertStatus(400);
        $g = $this->join('digital_wallet')->postJson('/api/hub/digital_wallet/kept', ['title' => 'Bike', 'data' => ['target' => 100]])->assertOk()->json('data.id');
        $this->postJson("/api/hub/digital_wallet/kept/$g/money", ['amount' => 40])->assertOk()->assertJsonPath('data.amount', 40);
        $this->postJson("/api/hub/digital_wallet/kept/$g/money", ['amount' => 41, 'out' => true])->assertStatus(400);
        $this->deleteJson("/api/hub/digital_wallet/kept/$g")->assertOk();
        $this->assertEquals($b - 50, $this->money($this->u));
        Livewire::actingAs(User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin']))->test(ManageHubOrders::class)
            ->callAction(TestAction::make('move')->table(HubEntry::find($bill)), ['to' => 'rejected'])->assertHasNoActionErrors();
        $this->assertEquals($b - 30, $this->money($this->u));
    }

    public function test_private_things_stay_private(): void
    {
        foreach (['health_records', 'wellness', 'tasks', 'notes', 'interior_planner', 'translator'] as $s) {
            $id = $this->join($s)->postJson("/api/hub/$s/kept", ['title' => 'Mine', 'data' => ['text' => 'secret']])->assertOk()->json('data.id');
            $this->postJson("/api/hub/$s/kept/$id", ['title' => 'New', 'data' => ['text' => 'b']])->assertOk()->assertJsonPath('data.title', 'New');
            $this->join($s, $this->seller)->getJson("/api/hub/$s/kept")->assertJsonCount(0, 'data');
            $this->deleteJson("/api/hub/$s/kept/$id")->assertNotFound();
        }
        $id = $this->join('cloud_storage')->postJson('/api/hub/cloud_storage/kept', ['title' => 'F', 'file' => UploadedFile::fake()->create('a b.txt', 20)])->assertOk()->json('data.id');
        $this->get("/api/hub/cloud_storage/files/$id")->assertOk();
        $this->as($this->seller)->getJson("/api/hub/cloud_storage/files/$id")->assertNotFound();
        config(['hub.max_storage' => 1000]);
        $this->join('cloud_storage')->postJson('/api/hub/cloud_storage/kept', ['title' => 'F', 'file' => UploadedFile::fake()->create('b.txt', 20)])->assertStatus(409);
        $file = HubEntry::find($id)->file;
        $this->deleteJson("/api/hub/cloud_storage/kept/$id")->assertOk();
        Storage::disk('local')->assertMissing($file);
    }

    public function test_games_and_lessons_keep_the_best_score(): void
    {
        $g = $this->item('gaming', 'Snake');
        foreach ([30 => 30, 10 => 30, 50 => 50] as $score => $best) {
            $this->join('gaming')->postJson('/api/hub/gaming/kept', ['title' => 'Snake', 'item_id' => $g->id, 'score' => $score])->assertOk()->assertJsonPath('data.amount', $best);
        }
        $this->getJson("/api/hub/gaming/items/{$g->id}/scores")->assertJsonCount(1, 'data')->assertJsonPath('data.0.score', 50);
    }

    public function test_chat_and_calls(): void
    {
        $s = $this->seller->id;
        $this->join('chat')->getJson('/api/hub/chat/chats')->assertJsonPath('data.0.unread', 1);
        $this->getJson("/api/hub/chat/chats/$s")->assertJsonCount(1, 'data');
        $this->getJson('/api/hub/chat/chats')->assertJsonPath('data.0.unread', 0);
        $this->getJson('/api/hub/chat/find?key=seller@superapp.test')->assertOk()->assertJsonPath('data.id', $s);
        $this->getJson('/api/hub/chat/find?key=sell')->assertNotFound();
        $m = $this->postJson("/api/hub/chat/chats/$s", ['text' => 'Hi'])->assertOk()->json('data.id');
        $this->join('chat', $this->someone())->getJson("/api/hub/chat/chats/$s")->assertJsonCount(0, 'data');
        $this->join('chat', $this->seller)->getJson("/api/hub/chat/chats/{$this->u->id}")->assertJsonPath('data.1.text', 'Hi');
        $this->as($this->u)->getJson("/api/hub/chat/chats/$s?after=$m")->assertJsonPath('read_to', $m);

        $c = $this->join('video_call')->postJson('/api/hub/video_call/calls', ['user_id' => $s, 'offer' => 'O'])->assertOk()->json('data.id');
        $this->as($this->seller)->getJson('/api/hub/video_call/calls')->assertJsonPath('incoming.offer', 'O');
        $this->postJson("/api/hub/video_call/calls/$c/answer", ['answer' => 'A'])->assertOk();
        $this->as($this->u)->getJson("/api/hub/video_call/calls/$c")->assertJsonPath('data.answer', 'A')->assertJsonPath('data.status', 'active');
        $this->as($this->someone())->getJson("/api/hub/video_call/calls/$c")->assertNotFound();
        $this->as($this->u)->postJson("/api/hub/video_call/calls/$c/end")->assertOk();
        $this->postJson('/api/hub/video_call/calls', ['user_id' => $s, 'offer' => 'O'])->assertOk();
        $this->travel(1)->minutes();
        $this->getJson('/api/hub/video_call/calls')->assertJsonPath('data.0.status', 'missed');
    }

    public function test_translator_and_ai(): void
    {
        Http::fake(['api.mymemory.translated.net/*' => Http::response(['responseStatus' => 200, 'responseData' => ['translatedText' => 'it&#39;s']]), 'generativelanguage.googleapis.com/*' => Http::response(['candidates' => [['content' => ['parts' => [['text' => 'Answer']]]]]])]);
        $this->join('translator')->postJson('/api/hub/translator/translate', ['text' => 'x', 'from' => 'ur', 'to' => 'en'])->assertOk()->assertJsonPath('text', "it's");
        $t = $this->item('ai_tools', 'Summarise');
        config(['services.gemini.key' => null]);
        $this->join('ai_tools')->postJson("/api/hub/ai_tools/items/{$t->id}/ask", ['text' => 'x'])->assertStatus(503);
        config(['services.gemini.key' => 'k']);
        $this->postJson("/api/hub/ai_tools/items/{$t->id}/ask", ['text' => 'x'])->assertOk()->assertJsonPath('data.data.text', 'Answer');
        $this->getJson('/api/hub/ai_tools/kept')->assertJsonCount(1, 'data');
    }

    public function test_office_can_add_an_app_and_entries(): void
    {
        $this->actingAs(User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin']));
        Livewire::test(ManageHubApps::class)->callAction('create', ['name' => 'Books', 'slug' => 'book_shop', 'color' => '#112233', 'kind' => 'cart', 'style' => 'grid', 'accent' => '#FFB300', 'config' => ['delivery_fee' => 3]])->assertHasNoActionErrors();
        $app = HubApp::latest('id')->first();
        Livewire::test(ManageHubEntries::class)->callAction('create', ['hub_app_id' => $app->id, 'title' => 'Atlas', 'price' => 20, 'sort' => 0])->assertHasNoActionErrors();
        $this->getJson('/api/hub/book_shop')->assertOk()->assertJsonPath('config.delivery_fee', 3);
        $this->getJson('/api/hub/book_shop/items')->assertJsonPath('data.0.title', 'Atlas');
        $fashion = HubApp::whereHas('vendorType', fn ($q) => $q->where('slug', 'fashion'))->first();
        Livewire::test(ManageHubApps::class)->callAction(TestAction::make('edit')->table($fashion), ['tagline' => 'New', 'config' => ['delivery_fee' => 9]])->assertHasNoActionErrors();
        $this->assertSame(['sizes', 'colours'], $fashion->fresh()->rule('options'));
        $this->assertEquals(9, $fashion->fresh()->rule('delivery_fee'));
    }
}
