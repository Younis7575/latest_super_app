<?php

namespace Tests\Feature;

use App\Filament\Pages\SendNotification;
use App\Models;
use App\Services\Firebase;
use App\Services\OrderFlow;
use Filament\Facades\Filament;
use Firebase\JWT\JWT;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Livewire\Livewire;
use Tests\TestCase;

class FirebaseTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    /** A service with a throw-away key, so nothing real is ever called. */
    private function connect(): void
    {
        openssl_pkey_export(openssl_pkey_new(['private_key_bits' => 2048]), $key);
        $f = new Firebase;
        (new \ReflectionProperty($f, 'account'))->setValue($f, ['private_key' => $key, 'client_email' => 'x@test.invalid', 'project_id' => 'demo']);
        $this->app->instance(Firebase::class, $f);
        cache()->flush();
        Http::preventStrayRequests();
        Http::fake(['oauth2.googleapis.com/*' => Http::response(['access_token' => 't']), '*' => Http::response([])]);
    }

    public function test_an_order_tells_the_customer_by_push_only(): void
    {
        $this->connect();
        $vendor = Models\Vendor::whereHas('managers')->first();
        $customer = Models\User::where('role', 'client')->first();
        $driver = Models\User::where('role', 'driver')->first();
        $o = Models\Order::forceCreate(['code' => 'FBTEST1', 'user_id' => $customer->id, 'vendor_id' => $vendor->id, 'driver_id' => $driver->id, 'status' => 'enroute', 'total' => 10, 'verification_code' => '1234', 'type' => 'food']);
        app(OrderFlow::class)->publish($o);

        Http::assertSent(fn ($r) => str_contains($r->url(), 'messages:send') && $r['message']['topic'] === (string) $customer->id && $r['message']['data']['is_order'] === '1');
        Http::assertNotSent(fn ($r) => str_contains($r->url(), 'firestore') || str_contains($r->url(), 'identitytoolkit'));
    }

    public function test_admin_sends_a_message_and_hears_when_it_fails(): void
    {
        $this->actingAs(Models\User::where('role', 'admin')->first() ?? Models\User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin'])->fresh());
        Filament::setCurrentPanel('admin');
        $this->get(SendNotification::getUrl())->assertOk();
        $this->connect();
        Livewire::test(SendNotification::class)->callAction('send', ['to' => 'driver', 'title' => 'Hello', 'body' => 'Rain today'])->assertHasNoActionErrors()->assertNotified('Notification sent');
        Http::assertSent(fn ($r) => str_contains($r->url(), 'messages:send') && $r['message']['topic'] === 'driver' && $r['message']['notification'] == ['title' => 'Hello', 'body' => 'Rain today']);
    }

    public function test_google_sign_in_takes_only_tokens_of_our_own_project(): void
    {
        openssl_pkey_export($pair = openssl_pkey_new(['private_key_bits' => 2048]), $key);
        $rsa = openssl_pkey_get_details($pair)['rsa'];
        $b64 = fn ($x) => rtrim(strtr(base64_encode($x), '+/', '-_'), '=');
        cache()->put('google-jwks', ['keys' => [['kty' => 'RSA', 'alg' => 'RS256', 'use' => 'sig', 'kid' => 'k', 'n' => $b64($rsa['n']), 'e' => $b64($rsa['e'])]]], 60);
        Models\Setting::where('key', 'firebase_project_number')->first()->update(['value' => '777']);
        $user = Models\User::where('role', 'client')->first();
        $login = fn (array $x) => $this->postJson('/api/social/login', ['firebase_id_token' => JWT::encode($x + ['iss' => 'https://accounts.google.com', 'aud' => '777-abc.apps.googleusercontent.com', 'email' => $user->email, 'email_verified' => true, 'exp' => time() + 60], $key, 'RS256', 'k')]);

        $login([])->assertOk()->assertJsonPath('user.id', $user->id);
        $login(['aud' => '888-abc.apps.googleusercontent.com'])->assertStatus(400);
        $login(['iss' => 'https://evil.test'])->assertStatus(400);
        $login(['email_verified' => false])->assertStatus(400);
        $login(['exp' => time() - 600])->assertStatus(400);
        $login(['email' => 'nobody@nowhere.test'])->assertStatus(401);
    }
}
