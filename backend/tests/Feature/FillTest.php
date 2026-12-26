<?php

namespace Tests\Feature;

use App\Models\HubApp;
use App\Models\HubEntry;
use App\Models\HubItem;
use App\Models\Order;
use App\Models\Product;
use App\Models\Service;
use App\Models\User;
use App\Models\Vendor;
use App\Models\Wallet;
use Database\Seeders\DatabaseSeeder;
use Database\Seeders\FillSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class FillTest extends TestCase
{
    use RefreshDatabase;

    public function test_it_fills_the_shops_once_and_every_picture_exists(): void
    {
        config(['demo.enabled' => true]);
        $this->seed(DatabaseSeeder::class);
        $before = Product::count();
        // Something the owner changed must stay as it is.
        $mine = Product::firstOrFail();
        $mine->update(['description' => 'My own words', 'price' => 77]);

        $this->seed(FillSeeder::class);
        $counts = fn () => [Product::count(), Service::count(), HubItem::count(), Order::count(), Vendor::count(), (float) Wallet::sum('balance')];
        $first = $counts();
        $this->assertGreaterThan($before + 100, $first[0]);
        $this->assertSame('My own words', $mine->fresh()->description);
        $this->assertEquals(77, $mine->fresh()->price);

        $this->seed(FillSeeder::class);
        $this->assertSame($first, $counts());

        // Every app where something can be ordered shows a few orders.
        $me = User::where('email', 'customer@superapp.test')->firstOrFail();
        $orders = ['cart', 'deal', 'auction', 'classified', 'courier', 'stay', 'hourly', 'slot', 'property', 'trip', 'event', 'job', 'course', 'bill', 'transfer'];
        foreach (HubApp::whereIn('kind', $orders)->with('vendorType')->get() as $app) {
            $this->assertGreaterThanOrEqual(2, $app->entries()->where('user_id', $me->id)->where('type', $app->kind)->count(), $app->vendorType->slug);
        }
        $this->assertSame('done', HubEntry::where('title', 'Water the plants')->value('status'));
        $this->assertGreaterThan(0, (float) Wallet::where('user_id', $me->id)->value('balance'));

        foreach (Product::all()->concat(Service::all()) as $x) {
            $this->assertNotEmpty($x->description, $x->name);
            foreach ($x->photos as $photo) {
                $this->assertTrue(Storage::disk('public')->exists($photo), "{$x->name}: {$photo}");
            }
        }
        foreach (HubItem::whereNotNull('photo')->pluck('photo') as $photo) {
            $this->assertTrue(Storage::disk('public')->exists($photo), $photo);
        }
    }
}
