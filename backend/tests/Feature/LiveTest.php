<?php

namespace Tests\Feature;

use App\Models;
use App\Models\User;
use App\Services\Dispatch;
use Firebase\JWT\JWT;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class LiveTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        cache()->flush();
        Http::preventStrayRequests();
        Http::fake(['*' => Http::response([])]);
    }

    private function as(User $u): static
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($u->createToken('t')->plainTextToken);
    }

    private function order(array $x = []): Models\Order
    {
        $o = Models\Order::forceCreate($x + ['code' => 'LIVE'.random_int(1000, 9999), 'user_id' => $this->customer()->id, 'vendor_id' => $this->manager()->vendor_id, 'status' => 'ready', 'total' => 10, 'verification_code' => '1234', 'type' => 'food']);
        $a = Models\DeliveryAddress::forceCreate(['user_id' => $o->user_id, 'name' => 'Home', 'address' => 'A', 'latitude' => 31.5, 'longitude' => 74.3]);
        $o->forceFill(['delivery_address_id' => $a->id])->save();

        return $o->fresh();
    }

    private function customer(): User
    {
        return User::where('email', 'customer@superapp.test')->first();
    }

    private function manager(): User
    {
        return User::where('email', 'vendor@superapp.test')->first();
    }

    private function driver(): User
    {
        return User::where('email', 'driver@gmail.com')->first();
    }

    private function stranger(string $role = 'client', array $x = []): User
    {
        return User::forceCreate($x + ['name' => 'S', 'email' => uniqid().'@x.test', 'phone' => uniqid('+'), 'password' => 'secret123', 'role' => $role, 'is_active' => true])->fresh();
    }

    public function test_only_people_on_the_order_follow_it_and_the_driver(): void
    {
        $d = $this->driver();
        $o = $this->order(['driver_id' => $d->id, 'status' => 'enroute']);
        $this->as($d)->postJson('/api/live/location', ['lat' => 31.5, 'long' => 74.3, 'rotation' => 90])->assertOk();
        $this->postJson('/api/live/location', ['lat' => 31.6, 'long' => 74.4])->assertOk();
        $this->postJson('/api/live/location', ['lat' => 200, 'long' => 74.4])->assertStatus(422);

        $this->as($this->customer())->getJson("/api/live/order/{$o->code}")->assertOk()->assertJsonPath('data.status', 'enroute')->assertJsonPath('data.driver_id', $d->id);
        $this->getJson("/api/live/driver/{$d->id}")->assertJsonPath('data.lat', 31.6);
        $this->postJson('/api/live/location', ['lat' => 1, 'long' => 1])->assertStatus(403);

        $this->as($this->stranger())->getJson("/api/live/order/{$o->code}")->assertStatus(404);
        $this->getJson("/api/live/driver/{$d->id}")->assertJsonPath('data', null);

        $o->update(['status' => 'delivered']);
        $this->as($this->customer())->getJson("/api/live/driver/{$d->id}")->assertJsonPath('data', null);
    }

    public function test_an_offer_goes_from_driver_to_driver_until_one_accepts(): void
    {
        $first = $this->driver();
        $second = $this->stranger('driver', ['is_online' => true, 'driver_type' => 'regular']);
        User::where('role', 'driver')->whereNotIn('id', [$first->id, $second->id])->update(['is_online' => false]);
        $first->update(['is_online' => true]);
        $o = $this->order();
        $got = app(Dispatch::class)->offer($o);
        [$a, $b] = $got->is($first) ? [$first, $second] : [$second, $first];

        $this->as($b)->getJson('/api/live/me')->assertJsonPath('data.new_order', null);
        $this->postJson('/api/taxi/order/asignment/reject', ['order_id' => $o->id])->assertOk(); // Not theirs: changes nothing.
        $alert = $this->as($a)->getJson('/api/live/me')->assertJsonPath('data.new_order.id', $o->id)->json('data.new_order');
        $this->assertIsString($alert['pickup']);
        $this->assertSame('', $alert['package_type']);
        $this->assertArrayHasKey('lat', json_decode($alert['dropoff'], true));

        $this->postJson('/api/taxi/order/asignment/reject', ['order_id' => $o->id])->assertOk();
        $this->getJson('/api/live/me')->assertJsonPath('data.new_order', null);
        $this->as($b)->getJson('/api/live/me')->assertJsonPath('data.new_order.id', $o->id);

        // No answer from the second one either; later the first one is asked again.
        $this->travel(2)->minutes();
        $this->getJson('/api/live/me')->assertJsonPath('data.new_order', null);
        $this->travel(6)->minutes();
        $this->as($a)->getJson('/api/live/me')->assertJsonPath('data.new_order.id', $o->id);
        $this->postJson('/api/taxi/order/asignment/accept', ['order_id' => $o->id])->assertOk();
        $this->getJson('/api/live/me')->assertJsonPath('data.new_order', null)->assertJsonPath('data.free', 0);
        $this->assertSame(0, Models\OrderOffer::count());
    }

    public function test_a_driver_who_comes_online_later_gets_the_waiting_order(): void
    {
        User::where('role', 'driver')->update(['is_online' => false]);
        $o = $this->order();
        $this->assertNull(app(Dispatch::class)->offer($o));
        $this->as($this->driver())->getJson('/api/live/me')->assertJsonPath('data.new_order', null);
        $this->driver()->update(['is_online' => true]);
        $this->as($this->driver())->getJson('/api/live/me')->assertJsonPath('data.new_order.id', $o->id);
    }

    public function test_chat_is_kept_here_and_only_for_the_two_sides(): void
    {
        Storage::fake('public');
        $o = $this->order(['driver_id' => $this->driver()->id, 'status' => 'enroute']);
        $path = "orders/{$o->code}/customerVendor/chats";
        $id = $this->as($this->customer())->postJson('/api/chat/messages', ['path' => $path, 'text' => 'Hello'])->assertOk()->assertJsonPath('data.userId', (string) $o->user_id)->json('data.id');
        $this->postJson('/api/chat/messages', ['path' => $path])->assertStatus(422);
        $this->postJson('/api/chat/notification', ['title' => 'T', 'body' => 'Hello', 'topic' => "vendor_{$o->vendor_id}", 'path' => $path])->assertOk();

        $this->as($this->manager())->getJson('/api/chat/messages?path='.$path)->assertJsonPath('data.0.text', 'Hello');
        $this->post('/api/chat/messages', ['path' => $path, 'photo' => UploadedFile::fake()->image('a.jpg')], ['Accept' => 'application/json'])->assertOk()->assertJsonPath('data.userId', "vendor_{$o->vendor_id}")->assertJsonCount(1, 'data.photos');
        $this->getJson("/api/chat/messages?after={$id}&path=".$path)->assertJsonCount(1, 'data');

        $this->as($this->driver())->getJson('/api/chat/messages?path='.$path)->assertStatus(403);
        $this->getJson('/api/chat/messages?path='.str_replace('customerVendor', 'customerDriver', $path))->assertOk()->assertJsonCount(0, 'data');
        $this->as($this->stranger())->getJson('/api/chat/messages?path='.$path)->assertStatus(403);
        $this->as($this->stranger('manager'))->postJson('/api/chat/messages', ['path' => $path, 'text' => 'x'])->assertStatus(403);
    }

    public function test_sign_up_login_and_password_need_nothing_from_firebase(): void
    {
        $me = ['name' => 'N', 'email' => 'n@x.test', 'phone' => '+923001112233', 'password' => 'secret123'];
        $this->postJson('/api/register', $me)->assertOk()->assertJsonStructure(['token', 'user'])->assertJsonMissingPath('fb_token');
        $this->postJson('/api/login', ['email' => 'n@x.test', 'password' => 'secret123'])->assertOk();

        // Forgotten password: code from our own server.
        $code = null;
        \Illuminate\Support\Facades\Log::listen(function ($m) use (&$code) {
            preg_match('/code is (\d{6})/', $m->message, $x) && $code = $x[1];
        });
        $this->postJson('/api/otp/send', ['phone' => $me['phone']])->assertOk();
        $token = $this->postJson('/api/otp/verify', ['phone' => $me['phone'], 'code' => $code])->assertOk()->json('token');
        $this->postJson('/api/password/reset/init', ['phone' => $me['phone'], 'password' => 'another12', 'verification_token' => 'x'])->assertStatus(400);
        $this->postJson('/api/password/reset/init', ['phone' => $me['phone'], 'password' => 'another12', 'verification_token' => $token])->assertOk();
        $this->postJson('/api/login', ['email' => 'n@x.test', 'password' => 'another12'])->assertOk();

        // With SMS on, the phone must be proved before the account is made.
        foreach (['otp_gateway' => 'sms', 'twilio_sid' => 'S1', 'twilio_token' => 'T', 'twilio_from' => '+1'] as $k => $v) {
            Models\Setting::where('key', $k)->first()->update(['value' => $v]);
        }
        $this->getJson('/api/app/settings')->assertJsonPath('strings.otpGateway', 'sms');
        $new = ['email' => 'm@x.test', 'phone' => '+923004445566'] + $me;
        $this->postJson('/api/register', $new)->assertStatus(400);
        $this->postJson('/api/otp/send', ['phone' => $new['phone']])->assertOk();
        $text = null;
        Http::assertSent(function ($r) use (&$text) {
            return str_contains($r->url(), 'api.twilio.com') && $r['To'] === '+923004445566' && ($text = $r['Body']);
        });
        $this->postJson('/api/otp/verify', ['phone' => $new['phone'], 'code' => substr($text, -6)])->assertOk();
        $this->postJson('/api/register', $new)->assertOk();
        Http::assertNotSent(fn ($r) => str_contains($r->url(), 'firebase') || str_contains($r->url(), 'identitytoolkit'));
    }

    public function test_apple_sign_in_needs_the_right_app_and_nonce(): void
    {
        openssl_pkey_export($pair = openssl_pkey_new(['private_key_bits' => 2048]), $key);
        $rsa = openssl_pkey_get_details($pair)['rsa'];
        $b64 = fn ($x) => rtrim(strtr(base64_encode($x), '+/', '-_'), '=');
        cache()->put('apple-jwks', ['keys' => [['kty' => 'RSA', 'alg' => 'RS256', 'use' => 'sig', 'kid' => 'k', 'n' => $b64($rsa['n']), 'e' => $b64($rsa['e'])]]], 60);
        $c = $this->customer();
        $go = fn (array $x, string $nonce = 'abc') => $this->postJson('/api/social/login', ['provider' => 'apple', 'nonce' => $nonce, 'firebase_id_token' => JWT::encode($x + ['iss' => 'https://appleid.apple.com', 'aud' => 'com.superapp.creativeitpark', 'nonce' => hash('sha256', 'abc'), 'email' => $c->email, 'email_verified' => true, 'exp' => time() + 60], $key, 'RS256', 'k')]);
        $go([])->assertOk()->assertJsonPath('user.id', $c->id);
        $go([], 'other')->assertStatus(400);
        $go(['aud' => 'com.other'])->assertStatus(400);
    }
}
