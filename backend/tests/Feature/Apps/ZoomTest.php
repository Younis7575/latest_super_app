<?php

namespace Tests\Feature\Apps;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class ZoomTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    private array $body = ['topic' => 'Team', 'start_time' => '2099-01-01T10:00:00Z'];

    protected function setUp(): void
    {
        parent::setUp();
        cache()->flush();
        Http::preventStrayRequests();
        config(['services.zoom' => ['account_id' => 'a', 'client_id' => 'b', 'client_secret' => 'c']]);
    }

    private function signIn(): void
    {
        $u = User::create(['name' => 'Z', 'email' => 'z@example.test', 'password' => 'secret-secret', 'role' => 'client']);
        $this->withToken($u->createToken('t')->plainTextToken);
    }

    public function test_only_for_signed_in_users(): void
    {
        $this->postJson('/api/zoom/meetings', $this->body)->assertUnauthorized();
    }

    public function test_without_keys_the_app_gets_a_clear_message(): void
    {
        config(['services.zoom.client_id' => null]);
        $this->signIn();
        $this->postJson('/api/zoom/meetings', $this->body)->assertStatus(503)->assertJsonPath('message', 'Zoom is not set up yet. Please contact support.');
    }

    public function test_it_creates_a_meeting_and_keeps_the_host_link_secret(): void
    {
        Http::fake([
            'zoom.us/oauth/token' => Http::response(['access_token' => 'tok']),
            'api.zoom.us/*' => Http::response(['id' => 123, 'topic' => 'Team', 'start_time' => '2099-01-01T10:00:00Z', 'join_url' => 'https://zoom.us/j/123', 'start_url' => 'https://zoom.us/s/secret'], 201),
        ]);
        $this->signIn();
        $r = $this->postJson('/api/zoom/meetings', $this->body)->assertCreated()->assertJsonPath('id', '123')->assertJsonPath('join_url', 'https://zoom.us/j/123');
        $this->assertStringNotContainsString('secret', $r->content());
        Http::assertSent(fn ($q) => $q->hasHeader('Authorization', 'Bearer tok') && $q['start_time'] === '2099-01-01T10:00:00Z');
    }

    public function test_a_refusal_by_zoom_is_no_success(): void
    {
        Http::fake(['*' => Http::response([], 400)]);
        $this->signIn();
        $this->postJson('/api/zoom/meetings', $this->body)->assertStatus(502);
    }
}
