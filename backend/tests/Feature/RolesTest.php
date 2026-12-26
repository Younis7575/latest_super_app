<?php

namespace Tests\Feature;

use App\Models\ConAppointment;
use App\Models\DocAppointment;
use App\Models\Order;
use App\Models\Payout;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Database\Seeders\FillSeeder;
use Database\Seeders\RolesSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class RolesTest extends TestCase
{
    use RefreshDatabase;

    public function test_drivers_shops_doctors_and_lawyers_find_work_once(): void
    {
        config(['demo.enabled' => true]);
        $this->seed([DatabaseSeeder::class, FillSeeder::class, RolesSeeder::class]);
        $counts = fn () => [Order::count(), Payout::count(), DocAppointment::count(), ConAppointment::count()];
        $first = $counts();
        $this->seed(RolesSeeder::class);
        $this->assertSame($first, $counts());

        $as = fn (string $mail) => Sanctum::actingAs(User::where('email', $mail)->firstOrFail());
        $as('driver@gmail.com');
        $this->assertCount(2, $this->getJson('/api/orders?type=assigned&page=1')->assertOk()->json('data'));
        $this->assertGreaterThanOrEqual(4, count($this->getJson('/api/orders?type=history&page=1')->assertOk()->json('data')));
        $this->assertGreaterThan(40, $this->getJson('/api/earning/user')->assertOk()->json('earning.amount'));

        $u = $as('vendor@superapp.test');
        $shop = $this->getJson("/api/vendor/{$u->vendor_id}/details")->assertOk();
        $this->assertGreaterThan(0, collect($shop->json('report'))->sum('value'));

        foreach (['doctor', 'doctor.heart', 'doctor.child', 'doctor.skin'] as $mail) {
            $mine = DocAppointment::whereHas('doctor.user', fn ($q) => $q->where('email', "{$mail}@superapp.test"));
            foreach ([DocAppointment::NEW, DocAppointment::ACCEPTED, DocAppointment::COMPLETED] as $status) {
                $this->assertGreaterThan(0, (clone $mine)->where('status', $status)->count(), "{$mail} {$status}");
            }
        }
        foreach (['lawyer', 'lawyer.business', 'lawyer.property', 'lawyer.criminal'] as $mail) {
            $mine = ConAppointment::whereHas('lawyer.user', fn ($q) => $q->where('email', "{$mail}@superapp.test"));
            foreach ([ConAppointment::NEW, ConAppointment::ACCEPTED, ConAppointment::COMPLETED] as $status) {
                $this->assertGreaterThan(0, (clone $mine)->where('status', $status)->count(), "{$mail} {$status}");
            }
        }
        foreach (['driver', 'vendor'] as $type) {
            $this->getJson("/api/app/faqs?type={$type}")->assertOk()->assertJsonCount(4);
        }
    }
}
