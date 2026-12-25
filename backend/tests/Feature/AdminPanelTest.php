<?php

namespace Tests\Feature;

use App\Filament\Resources\OrderResource\Pages\ManageOrders;
use App\Filament\Resources\ProductResource\Pages\ManageProducts;
use App\Filament\Resources\UserResource\Pages\ManageUsers;
use App\Filament\Resources\VendorTypeResource\Pages\ManageVendorTypes;
use App\Models;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class AdminPanelTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    private function admin(): Models\User
    {
        cache()->flush();

        return Models\User::where('role', 'admin')->first() ?? Models\User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin']);
    }

    public function test_only_admins_get_in_and_every_page_opens(): void
    {
        $this->get('/admin')->assertRedirect('/admin/login');
        $this->get('/admin/login')->assertOk();
        $this->actingAs(Models\User::where('role', 'manager')->first())->get('/admin')->assertForbidden();
        $this->actingAs($this->admin()->fresh())->get('/admin')->assertOk();
        foreach (Filament::getPanel('admin')->getResources() as $resource) {
            $this->get($resource::getUrl())->assertOk();
        }
        foreach (['privacy/policy', 'pages/terms', 'pages/contact', 'support/chat'] as $p) {
            $this->get($p)->assertOk();
        }
    }

    public function test_every_edit_and_create_form_opens(): void
    {
        $this->actingAs($this->admin()->fresh());
        foreach (Filament::getPanel('admin')->getResources() as $resource) {
            $page = Livewire::test($resource::getPages()['index']->getPage())->assertOk();
            if ($resource::canCreate()) {
                $page->mountAction('create')->assertHasNoErrors()->unmountAction();
            }
            $record = $resource::getModel()::first();
            if ($record && collect($page->instance()->getTable()->getRecordActions())->contains(fn ($a) => $a->getName() === 'edit')) {
                $page->mountAction(TestAction::make('edit')->table($record))->assertHasNoErrors();
            }
        }
    }

    public function test_admin_changes_reach_the_app(): void
    {
        $this->actingAs($this->admin()->fresh());
        $app = Models\VendorType::where('slug', 'food')->first();
        Livewire::test(ManageVendorTypes::class)->callAction(TestAction::make('edit')->table($app), ['name' => 'Tasty', 'is_active' => true])->assertHasNoActionErrors();
        $this->getJson('/api/vendor/types')->assertJsonFragment(['name' => 'Tasty', 'slug' => 'food']);

        $vendor = Models\Vendor::first();
        Livewire::test(ManageProducts::class)->callAction('create', ['vendor_id' => $vendor->id, 'name' => 'Panel Product', 'price' => 5, 'discount_price' => 0, 'is_active' => true])->assertHasNoActionErrors();
        $this->getJson('/api/search?type=product&keyword=Panel')->assertJsonPath('data.0.name', 'Panel Product');

        $c = Models\User::where('email', 'customer@superapp.test')->first();
        Livewire::test(ManageUsers::class)->callAction(TestAction::make('wallet')->table($c), ['way' => 'credit', 'amount' => 25, 'reason' => 'x'])->assertHasNoActionErrors();
        $this->assertEquals(225, $c->wallet->fresh()->balance);

        $o = Models\Order::create(['code' => 'T1', 'verification_code' => '1', 'type' => 'food', 'user_id' => $c->id, 'vendor_id' => $vendor->id, 'total' => 10]);
        Livewire::test(ManageOrders::class)->mountAction(TestAction::make('view')->table($o))->assertHasNoErrors();
        Livewire::test(ManageOrders::class)->callAction(TestAction::make('status')->table($o), ['status' => 'preparing'])->assertHasNoActionErrors();
        $this->assertSame('preparing', $o->fresh()->status);
    }
}
