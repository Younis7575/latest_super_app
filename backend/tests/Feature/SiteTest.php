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

/** The public website, and the contact form that the app uses too. */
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

    public function test_the_website_is_only_an_overview(): void
    {
        $home = $this->get('/')->assertOk()->assertSee('Mall')->assertDontSee('Sign in')->assertDontSee('Basket');
        $this->assertStringNotContainsString('/admin', $home->content());
        preg_match_all('~href="([^"#]+)"~', $home->content(), $m);
        foreach (array_unique($m[1]) as $link) {
            if (! preg_match('~\\.(css|png)~', $link)) {
                $this->get($link)->assertOk();
            }
        }
        preg_match_all('~site/((?:screens|apps)/[a-z0-9_]+\\.(?:jpg|webp))~', $home->content(), $m);
        foreach (Models\VendorType::where('is_active', true)->pluck('slug') as $slug) { // every app has its picture, once
            $this->assertSame(1, count(array_keys($m[1], "apps/{$slug}.webp")), $slug);
        }
        $this->assertStringNotContainsString('New in the app.', $home->content());
        foreach ($m[1] as $file) {
            $this->assertFileExists(public_path("site/{$file}"));
        }
        foreach (['shops', 'products/1', 'services/1', 'cart', 'login', 'signup', 'account', 'orders', 'checkout/1'] as $p) {
            $this->get("/{$p}")->assertNotFound();
        }
        $this->get('/nothing-here')->assertNotFound()->assertSee('This page does not exist');
    }

    public function test_the_pages_of_the_app_and_the_admin_panel_stay(): void
    {
        foreach (['privacy/policy', 'pages/terms', 'pages/contact', 'support/chat', 'register', 'stripe', 'preview/share/product/'.Models\Product::where('is_active', true)->value('id')] as $p) {
            $this->get("/{$p}")->assertOk()->assertDontSee('<nav', false);
        }
        $this->get('/admin')->assertRedirect('/admin/login');
        $this->get('/admin/login')->assertOk();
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
