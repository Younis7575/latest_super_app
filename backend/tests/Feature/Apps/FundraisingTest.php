<?php

namespace Tests\Feature\Apps;

use App\Models\FundraisingCampaign;
use App\Models\FundraisingDonation;
use App\Models\FundraisingEvent;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class FundraisingTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        cache()->flush();
    }

    public function call($method, $uri, $parameters = [], $cookies = [], $files = [], $server = [], $content = null)
    {
        $this->app['auth']->forgetGuards();

        return parent::call($method, $uri, $parameters, $cookies, $files, $server, $content);
    }

    private function as(string $email): static
    {
        return $this->withToken(User::where('email', $email)->first()->createToken('t')->plainTextToken);
    }

    public function test_campaigns_have_the_shape_the_app_reads(): void
    {
        $c = $this->getJson('/api/dashboard')->assertOk()->assertJsonCount(3, 'campaigns.data')->json('campaigns.data.0');
        $this->assertSame(['8000.00', '0.00', '8000.00'], [$c['our_goal'], $c['raised'], $c['to_go']]);
        $this->assertIsInt($c['id']);
        $this->assertSame('storage/fundraising/fr-health.jpg', $c['image']);
        $this->getJson("/api/campaign/details?id={$c['id']}")->assertOk()->assertJsonPath('data.campaign.title', $c['title'])->assertJsonPath('data.image_path', '..');
        $this->getJson('/api/campaigns')->assertJsonCount(3, 'data.campaigns');
        FundraisingCampaign::whereKey($c['id'])->update(['is_active' => false]);
        $this->getJson("/api/campaign/details?id={$c['id']}")->assertNotFound();
        $this->getJson('/api/dashboard')->assertJsonCount(2, 'campaigns.data');
    }

    public function test_events(): void
    {
        $json = $this->getJson('/api/events')->assertOk()->assertJsonPath('success.0', 'Events')->assertJsonCount(2, 'data.categories')->assertJsonCount(3, 'data.recent_events.events')->json('data.events');
        $e = $json['events'][0];
        $this->assertIsInt($e['category_id']);
        $this->getJson("/api/event/details?id={$e['id']}")->assertOk()->assertJsonPath('event.title', $e['title'])->assertJsonPath('event.created_at', FundraisingEvent::find($e['id'])->starts_at->toISOString());
        $this->getJson('/api/event/details?id=999')->assertNotFound();
    }

    public function test_a_donation_is_paid_from_the_wallet_of_the_signed_in_user(): void
    {
        $me = User::where('email', 'customer@superapp.test')->first();
        $other = User::where('email', 'driver@gmail.com')->first();
        $id = FundraisingCampaign::value('id');
        $json = ['Accept' => 'application/json'];
        $body = ['campaign_id' => (string) $id, 'user_id' => (string) $other->id, 'amount' => '20.0', 'currency' => '', 'payment_method' => 'wallet'];

        $this->post('/api/campaign/donation/submit', $body, $json)->assertUnauthorized();
        $this->getJson("/api/campaign/donation/history/{$me->id}")->assertUnauthorized();

        $this->as($me->email)->post('/api/campaign/donation/submit', $body)->assertOk()->assertJsonStructure(['message' => ['success' => [0]]]);
        $this->assertEquals(180, $me->wallet->fresh()->balance);
        $this->assertSame($me->id, FundraisingDonation::sole()->user_id);
        $this->getJson("/api/campaign/details?id={$id}")->assertJsonPath('data.campaign.raised', '20.00');

        foreach (['-5', '0', '1.005', '1e3', 'abc'] as $bad) {
            $this->post('/api/campaign/donation/submit', ['amount' => $bad] + $body, $json)->assertStatus(422);
        }
        $this->post('/api/campaign/donation/submit', ['amount' => '180.01'] + $body, $json)->assertStatus(400);
        $this->post('/api/campaign/donation/submit', ['campaign_id' => 999] + $body, $json)->assertNotFound();
        $this->assertEquals(180, $me->wallet->fresh()->balance);
        $this->assertSame(1, FundraisingDonation::count());

        $this->getJson("/api/campaign/donation/history/{$other->id}")->assertJsonCount(1, 'data.donation_histories')->assertJsonPath('data.donation_histories.0.amount', '20.00');
        $this->as($other->email)->getJson("/api/campaign/donation/history/{$me->id}")->assertOk()->assertJsonCount(0, 'data.donation_histories');
    }
}
