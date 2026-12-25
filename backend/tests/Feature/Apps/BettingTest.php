<?php

namespace Tests\Feature\Apps;

use App\Filament\Resources\BettingMatchResource\Pages\ManageBettingMatches;
use App\Filament\Resources\BettingQuestionResource\Pages\ManageBettingQuestions;
use App\Models\BettingBet;
use App\Models\BettingLeague;
use App\Models\BettingMatch;
use App\Models\BettingQuestion;
use App\Models\User;
use App\Services\BettingService;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use Tests\TestCase;

class BettingTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    private User $me;

    private User $other;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        cache()->flush();
        $this->me = User::where('email', 'customer@superapp.test')->first();
        $this->other = User::where('email', 'driver@gmail.com')->first();
        $this->other->wallet->update(['balance' => 100]);
    }

    public function call($method, $uri, $parameters = [], $cookies = [], $files = [], $server = [], $content = null)
    {
        if (str_starts_with($uri, '/api')) {
            $this->app['auth']->forgetGuards();
        }

        return parent::call($method, $uri, $parameters, $cookies, $files, $server, $content);
    }

    private function as(User $u): static
    {
        return $this->withToken($u->createToken('t')->plainTextToken);
    }

    private function balance(User $u): float
    {
        return $u->wallet->fresh()->balance;
    }

    private function bet(array $match, int $option, mixed $stake, array $more = [])
    {
        return $this->postJson('/api/prediction', $more + [
            'user_id' => 1, 'invest_amount' => $stake, 'match_id' => $match['id'], 'betoption_id' => $match['options'][$option]['id'],
            'betquestion_id' => $match['questions'][0]['id'], 'return_amount' => 99999,
        ]);
    }

    public function test_home_sports_and_news(): void
    {
        $home = $this->getJson('/api/index')->assertOk()->assertJsonCount(2, 'matches')->assertJsonCount(2, 'up_com_matche')->assertJsonCount(2, 'category')->json();
        $this->assertSame('../../../storage/betting/bt-ban-cricket.jpg', $home['slider'][0]['image']);
        $m = collect($home['matches'])->firstWhere('team_1', 'Red Lions');
        $this->assertSame(['Red Lions', 'Draw', 'Blue Sharks', 'Both teams score: Yes', 'Both teams score: No'], array_column($m['options'], 'option_name'));
        $this->assertSame('1.80', $m['options'][0]['ratio2']);
        $this->getJson('/api/category/football')->assertOk()->assertJsonCount(2, 'matches')->assertJsonPath('matches.0.status', 0)->assertJsonPath('matches.1.status', 1);
        $this->getJson('/api/category/none')->assertNotFound()->assertJsonStructure(['error']);
        $this->getJson('/api/news')->assertOk()->assertJsonCount(2, 'news')->assertJsonStructure(['news' => [['image_url', 'created_at']]]);

        BettingQuestion::where('betting_match_id', $m['id'])->update(['status' => 'closed']);
        $this->getJson('/api/index')->assertJsonCount(1, 'matches');
    }

    public function test_bets_use_the_servers_odds_and_the_signed_in_users_wallet(): void
    {
        $m = $this->getJson('/api/category/football')->json('matches.0');
        $this->bet($m, 0, '10')->assertUnauthorized();
        $this->getJson("/api/bet-log/{$this->me->id}")->assertUnauthorized();
        $this->getJson("/api/profile-setting/{$this->me->id}")->assertUnauthorized();

        $this->as($this->me)->bet($m, 0, '10')->assertOk()->assertJsonPath('log.return_amount', '18.00')->assertJsonPath('log.remaining_balance', '190.00');
        $this->assertEquals(190, $this->balance($this->me));
        // The app names the first question even for an option of the second.
        $this->bet($m, 3, 5.0)->assertOk();
        $this->assertSame($m['questions'][1]['id'], BettingBet::latest('id')->first()->betting_question_id);

        foreach ([-5, 0, 1.005, 'abc', ''] as $bad) {
            $this->bet($m, 0, $bad)->assertStatus(422)->assertJsonStructure(['error']);
        }
        $this->bet($m, 0, '0.50')->assertStatus(400);
        $this->bet($m, 0, 190)->assertStatus(400)->assertJsonPath('error', 'Insufficient wallet balance');
        $this->bet($m, 0, 491)->assertStatus(400)->assertJsonPath('error', 'The maximum stake on this option is 500.00');
        $elsewhere = $this->getJson('/api/category/cricket')->json('matches.0');
        $this->bet($m, 0, 5, ['match_id' => $elsewhere['id']])->assertNotFound();
        $this->assertEquals(185, $this->balance($this->me));
        $this->assertSame(2, BettingBet::count());

        // Whatever number is in the address, you see yourself.
        $this->getJson("/api/bet-log/{$this->other->id}")->assertJsonCount(2, 'logs')->assertJsonPath('logs.1.status', 0)->assertJsonPath('logs.1.betoption.option_name', 'Red Lions');
        $this->getJson("/api/profile-setting/{$this->other->id}")->assertJsonPath('user.id', $this->me->id)->assertJsonPath('user.balance', 185);
        $this->as($this->other)->getJson("/api/bet-log/{$this->me->id}")->assertJsonCount(0, 'logs');
    }

    public function test_no_bets_after_betting_stops(): void
    {
        $m = $this->getJson('/api/category/football')->json('matches.0');
        $this->as($this->me);
        BettingMatch::whereKey($m['id'])->update(['ends_at' => now()->subMinute()]);
        $this->bet($m, 0, 10)->assertStatus(400);
        BettingMatch::whereKey($m['id'])->update(['ends_at' => now()->addDay()]);
        app(BettingService::class)->setOpen(BettingQuestion::find($m['questions'][0]['id']), false);
        $this->bet($m, 0, 10)->assertStatus(400)->assertJsonPath('error', 'Betting on this match is closed');
        $this->assertEquals(200, $this->balance($this->me));
    }

    public function test_a_result_is_paid_exactly_once(): void
    {
        $m = $this->getJson('/api/category/football')->json('matches.0');
        $this->as($this->me)->bet($m, 0, 10)->assertOk();
        $this->as($this->other)->bet($m, 2, 40)->assertOk();
        $q = BettingQuestion::find($m['questions'][0]['id']);
        $stale = BettingQuestion::find($q->id);

        // Odds changed after the bet do not change what it pays.
        $q->options()->update(['ratio' => 9]);
        $admin = User::where('role', 'admin')->first() ?? User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin']);
        $this->actingAs($admin->fresh());
        Livewire::test(ManageBettingQuestions::class)->callAction(TestAction::make('settle')->table($q), ['option' => $m['options'][0]['id']])->assertHasNoActionErrors();
        $this->assertEquals([208, 60], [$this->balance($this->me), $this->balance($this->other)]);

        $betting = app(BettingService::class);
        $this->assertFalse($betting->settle($stale, $m['options'][2]['id']));
        $this->assertFalse($betting->cancel($stale));
        $this->assertFalse($betting->setOpen($stale, true));
        $betting->cancelMatch(BettingMatch::find($m['id']));
        $this->assertEquals([208, 60], [$this->balance($this->me), $this->balance($this->other)]);
        $this->assertSame([1, -1], BettingBet::orderBy('id')->pluck('status')->all());
        $this->as($this->other)->getJson('/api/bet-log')->assertJsonPath('logs.0.status', -1)->assertJsonPath('logs.0.return_amount', '0.00');
    }

    public function test_calling_a_match_off_refunds_every_open_bet(): void
    {
        $m = $this->getJson('/api/category/football')->json('matches.0');
        $this->as($this->me)->bet($m, 0, 10)->assertOk();
        $this->bet($m, 4, 7.5)->assertOk();
        $this->other->delete();
        $admin = User::where('role', 'admin')->first() ?? User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin']);
        $this->actingAs($admin->fresh());
        Livewire::test(ManageBettingMatches::class)->callAction(TestAction::make('cancel')->table(BettingMatch::find($m['id'])))->assertHasNoActionErrors();
        $this->assertEquals(200, $this->balance($this->me));
        $this->assertSame([2, 2], BettingBet::pluck('status')->all());
        $this->assertFalse(app(BettingService::class)->cancel(BettingQuestion::find($m['questions'][0]['id'])));
        $this->assertEquals(200, $this->balance($this->me));
        $this->getJson('/api/index')->assertJsonCount(1, 'matches');
    }

    public function test_an_admin_can_add_a_match_and_a_question(): void
    {
        $admin = User::where('role', 'admin')->first() ?? User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin']);
        $this->actingAs($admin->fresh());
        Livewire::test(ManageBettingMatches::class)->callAction('create', [
            'betting_league_id' => BettingLeague::value('id'), 'team_1' => 'New A', 'team_2' => 'New B', 'starts_at' => now()->subHour()->toDateTimeString(), 'ends_at' => now()->addHour()->toDateTimeString(), 'is_active' => true,
        ])->assertHasNoActionErrors();
        $match = BettingMatch::where('team_1', 'New A')->sole();
        $option = fn ($name) => ['name' => $name, 'ratio' => 2, 'min_stake' => 1, 'max_stake' => 50, 'is_active' => true];
        Livewire::test(ManageBettingQuestions::class)->callAction('create', ['betting_match_id' => $match->id, 'question' => 'Who will win?', 'options' => [$option('New A'), $option('New B')]])->assertHasNoActionErrors();
        $this->getJson('/api/index')->assertJsonFragment(['team_1' => 'New A'])->assertJsonFragment(['option_name' => 'New B', 'bet_limit' => '50.00']);
    }
}
