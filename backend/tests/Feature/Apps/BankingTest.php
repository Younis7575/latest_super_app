<?php

namespace Tests\Feature\Apps;

use App\Filament\Resources\BankingRequestResource\Pages\ManageBankingRequests;
use App\Models\BankingRequest;
use App\Models\User;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Symfony\Component\HttpKernel\Exception\HttpException;
use Tests\TestCase;

class BankingTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        cache()->flush();
    }

    public function call($method, $uri, $parameters = [], $cookies = [], $files = [], $server = [], $content = null)
    {
        $this->app['auth']->forgetGuards();

        return parent::call($method, $uri, $parameters, $cookies, $files, $server, $content);
    }

    private function user(string $email = 'customer@superapp.test'): User
    {
        return User::where('email', $email)->first();
    }

    private function as(string $email): static
    {
        return $this->withToken($this->user($email)->createToken('t')->plainTextToken);
    }

    private function balance(string $email = 'customer@superapp.test'): float
    {
        return $this->user($email)->wallet->balance;
    }

    public function test_lists_need_a_login_and_show_only_your_own(): void
    {
        foreach (['transfer', 'deposit', 'withdrawels'] as $p) {
            $this->getJson("/api/{$p}/get/12")->assertStatus(401);
        }
        $this->as('customer@superapp.test')->getJson('/api/deposit/get/12')->assertOk()->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.status', 'Pending')->assertJsonPath('data.0.amount', '50.00')->assertJsonPath('data.0.admin_feedback', null);
        $this->getJson('/api/withdrawels/get/12')->assertJsonCount(1, 'data')->assertJsonPath('data.0.withdraw_information', null);
        $id = $this->user()->id;
        $this->as('driver@gmail.com')->getJson("/api/deposit/get/{$id}")->assertJsonCount(0, 'data');
        $this->getJson("/api/withdrawels/get/{$id}")->assertJsonCount(0, 'data');
        $this->as('taxi@superapp.test')->getJson("/api/transfer/get/{$id}")->assertJsonCount(0, 'data');
    }

    public function test_a_wallet_transfer_shows_on_both_sides(): void
    {
        $c = $this->user();
        $d = $this->user('driver@gmail.com');
        $this->as($c->email)->postJson('/api/wallet/address/transfer', ['wallet_address' => $d->wallet->address, 'amount' => 7.5, 'password' => '12345678'])->assertOk();
        $row = $this->getJson('/api/transfer/get/12')->assertOk()->assertJsonCount(3, 'data')->json('data.0');
        $this->assertSame([(string) $c->id, (string) $d->id, '0.00', '7.50', 'Successful'], [$row['sender_id'], $row['reciver_id'], $row['is_credit'], $row['is_debit'], $row['status']]);
        $this->assertSame([$c->name, $d->name], [$row['usersender'][0]['name'], $row['usersreciver'][0]['name']]);
        $this->assertArrayNotHasKey('email', $row['usersreciver'][0]);
        $this->as($d->email)->getJson('/api/transfer/get/12')->assertJsonPath('data.0.is_credit', '7.50')->assertJsonPath('data.0.usersender.0.name', $c->name)->assertJsonPath('data.0.reciver_id', (string) $d->id);
    }

    public function test_money_moves_exactly_once(): void
    {
        $this->assertEquals(200, $this->balance());
        $this->postJson('/api/banking/deposits', ['amount' => 5, 'payment_method' => 'Cash'])->assertStatus(401);
        $id = $this->as('customer@superapp.test')->postJson('/api/banking/deposits', ['amount' => 30, 'payment_method' => 'Cash', 'status' => 'approved', 'user_id' => 1])->assertOk()->assertJsonPath('data.status', 'Pending')->json('data.id');
        $this->assertEquals(200, $this->balance());
        $stale = BankingRequest::find($id);
        BankingRequest::find($id)->review(true);
        $this->assertEquals(230, $this->balance());
        foreach ([true, false] as $again) {
            try {
                $stale->review($again);
                $this->fail('Handled twice');
            } catch (HttpException $e) {
                $this->assertSame(400, $e->getStatusCode());
            }
        }
        $this->assertEquals(230, $this->balance());

        $take = ['payment_method' => 'Bank', 'account' => 'X 1'];
        $this->postJson('/api/banking/withdrawals', ['amount' => 230.01] + $take)->assertStatus(400);
        $this->postJson('/api/banking/withdrawals', ['amount' => -5] + $take)->assertStatus(422);
        $this->postJson('/api/banking/withdrawals', ['amount' => 5, 'payment_method' => 'Bank'])->assertStatus(422);
        $this->assertSame(1, BankingRequest::where('type', 'withdrawal')->count());
        $a = $this->postJson('/api/banking/withdrawals', ['amount' => 200] + $take)->assertOk()->json('data.id');
        $this->assertEquals(30, $this->balance());
        BankingRequest::find($a)->review(false);
        $this->assertEquals(230, $this->balance());
        $b = $this->postJson('/api/banking/withdrawals', ['amount' => 100] + $take)->json('data.id');
        BankingRequest::find($b)->review(true);
        $this->assertEquals(130, $this->balance());
    }

    public function test_admin_buttons(): void
    {
        $this->actingAs(User::where('role', 'admin')->first() ?? User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin'])->fresh());
        $open = BankingRequest::where('status', 'pending')->first();
        Livewire::test(ManageBankingRequests::class)->callAction(TestAction::make('approve')->table($open))->assertHasNoActionErrors()->assertActionHidden(TestAction::make('approve')->table($open));
        $this->assertEquals(250, $this->balance());
        $new = ['user_id' => $this->user()->id, 'type' => 'withdrawal', 'payment_method' => 'Bank', 'account' => '1'];
        Livewire::test(ManageBankingRequests::class)->callAction('create', ['amount' => 999] + $new);
        $this->assertSame(0, BankingRequest::where('status', 'pending')->count());
        Livewire::test(ManageBankingRequests::class)->callAction('create', ['amount' => 50] + $new)->assertHasNoActionErrors();
        $this->assertEquals(200, $this->balance());
        Livewire::test(ManageBankingRequests::class)->callAction(TestAction::make('reject')->table(BankingRequest::latest('id')->first()), ['note' => 'No'])->assertHasNoActionErrors();
        $this->assertEquals(250, $this->balance());
    }
}
