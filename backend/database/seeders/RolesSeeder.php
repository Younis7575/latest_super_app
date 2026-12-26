<?php

namespace Database\Seeders;

use App\Models;
use App\Models\ConAppointment;
use App\Models\DocAppointment;
use App\Models\User;
use App\Services\AppointmentDesk;
use App\Services\WalletService;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * Work for the test accounts of the other side: deliveries and rides for the drivers, sales for the shops,
 * visits for the doctors and cases for the lawyers. Runs once after FillSeeder (deploy/deploy.php remembers that)
 * and only adds.
 */
class RolesSeeder extends FillSeeder
{
    private const DONE = 'DEMOROLE01';

    public function run(): void
    {
        $customer = User::where('email', 'customer@superapp.test')->first();
        $this->people = User::where('email', 'like', '%@people.superapp.test')->orderBy('id')->get()->all();
        if (! config('demo.enabled') || ! $customer || ! $this->people || Models\Order::where('code', self::DONE)->exists()) {
            return;
        }
        DB::transaction(function () use ($customer) {
            Models\Page::firstOrCreate(['slug' => 'about'], ['title' => 'About us', 'body' => '<p>One app for shops, food, rides, doctors, lawyers and many more services.</p><p>Write your own text in the admin panel under Pages.</p>']);
            foreach ([
                ['driver', 'How do I get orders?', 'Press GO on the first page. While you are online, new orders near you are offered to you with a sound.'],
                ['driver', 'How do I finish an order?', 'Open the order and hold the button at the bottom: once to start the way, once more when it is handed over.'],
                ['driver', 'Can I drive another vehicle?', 'Yes. Add it under Vehicle Details. It can be used after it has been checked.'],
                ['driver', 'How do I get my money?', 'Open Finance, save the account you are paid to and ask for a payout.'],
                ['vendor', 'How do I accept an order?', 'Open it under Orders and change its status. The customer sees every change at once.'],
                ['vendor', 'How do I hide an item for a while?', 'Press the cross next to it. It comes back when you press the button again.'],
                ['vendor', 'How do I close my shop for today?', 'Use the switch on the Vendor page. Customers can not order until you open it again.'],
                ['vendor', 'How do I get my money?', 'Save an account under Payment Accounts, then ask for a payout on the Vendor page.'],
            ] as [$type, $title, $body]) {
                Models\Faq::firstOrCreate(compact('type', 'title'), compact('body'));
            }
            foreach ($this->people as $i => $u) {
                Models\DeliveryAddress::firstOrCreate(['user_id' => $u->id, 'name' => 'Home'], ['address' => ['Model Town', 'Johar Town', 'Garden Town', 'DHA Phase 5', 'Gulberg II', 'Cavalry Ground'][$i % 6].', Lahore', 'city' => 'Lahore', 'state' => 'Punjab', 'country' => 'Pakistan',
                    'latitude' => 31.5204 + sin($i * 1.7) * .03, 'longitude' => 74.3587 + cos($i * 1.7) * .03, 'is_default' => true]);
            }
            $this->sales(); // first: lists show the highest number on top
            $this->deliveries($customer);
            $this->trips();
            $this->visits($customer);
            $this->cases($customer);
        });
    }

    private function shop(string $slug): ?Models\Vendor
    {
        return Models\Vendor::where('email', "shop.{$slug}@superapp.test")->first();
    }

    /** What a partner has earned, where it is paid to, and two payouts of before. */
    private function money(User $u, float $amount): void
    {
        $owner = $u->vendor_id ? ['vendor_id' => $u->vendor_id] : ['user_id' => $u->id];
        Models\Earning::firstOrCreate($owner)->increment('amount', $amount);
        $account = Models\PaymentAccount::create(['user_id' => $u->id, 'vendor_id' => $u->vendor_id, 'name' => 'Sample bank account', 'number' => 'SAMPLE-0000-'.str_pad((string) $u->id, 4, '0', STR_PAD_LEFT), 'instructions' => 'Sample account for testing. No money can be sent here.', 'is_active' => true]);
        foreach ([[round($amount / 3), 'paid', 12], [round($amount / 5), 'pending', 1]] as [$sum, $status, $days]) {
            Models\Payout::create(['user_id' => $u->id, 'vendor_id' => $u->vendor_id, 'payment_account_id' => $account->id, 'amount' => $sum, 'status' => $status])->forceFill(['created_at' => now()->subDays($days)])->saveQuietly();
        }
    }

    private function deliveries(User $customer): void
    {
        $driver = User::where('email', 'driver@gmail.com')->first();
        if (! $driver) {
            return;
        }
        // Two on the way, the others are the history.
        foreach (array_reverse([['food', 'enroute', 0], ['grocery', 'ready', 0], ['pharmacy', 'delivered', 1], ['food', 'delivered', 2], ['commerce', 'delivered', 3], ['grocery', 'delivered', 5], ['food', 'delivered', 7]], true) as $i => [$slug, $status, $days]) {
            $v = $this->shop($slug);
            $items = $v ? $v->products()->orderBy('id')->get() : collect();
            if ($items->count() < 5) {
                continue;
            }
            $o = $this->order($i === 1 ? $customer : $this->people[$i], $v, [[$items[$i % 5], 1 + $i % 2], [$items[($i + 2) % 5], 1]], $status, now()->subDays($days)->subMinutes(25 + $i * 9), $driver->id);
            $i === 0 && $o->update(['code' => self::DONE]);
        }
        $this->money($driver, 64);
        app(WalletService::class)->credit($driver, 40, 'Sample top-up');
    }

    private function trips(): void
    {
        $driver = User::where('email', 'taxi@superapp.test')->first();
        $kind = $driver ? Models\Vehicle::where('driver_id', $driver->id)->value('vehicle_type_id') : null;
        if (! $kind) {
            return;
        }
        foreach (array_reverse([['Gulberg III, Lahore', 31.5167, 74.3520, 'Allama Iqbal Airport, Lahore', 31.5216, 74.4036, 9.8, 24, 1], ['Liberty Market, Lahore', 31.5102, 74.3441, 'Badshahi Mosque, Lahore', 31.5881, 74.3107, 11.2, 31, 2], ['Model Town, Lahore', 31.4835, 74.3260, 'Mall Road, Lahore', 31.5497, 74.3436, 8.6, 22, 4], ['Johar Town, Lahore', 31.4697, 74.2728, 'Gulberg III, Lahore', 31.5167, 74.3520, 10.4, 27, 6]], true) as $i => [$from, $a, $b, $to, $c, $d, $km, $min, $days]) {
            $fare = [2.0, round($km * .5, 2), round($min * .05, 2)];
            $at = now()->subDays($days)->setTime(10 + $i * 2, 20);
            $o = Models\Order::create(['code' => Str::upper(Str::random(10)), 'verification_code' => (string) random_int(1000, 9999), 'type' => 'taxi', 'status' => 'delivered', 'payment_status' => 'successful', 'user_id' => $this->people[$i]->id, 'driver_id' => $driver->id,
                'payment_method_id' => Models\PaymentMethod::where('is_cash', true)->value('id'), 'sub_total' => array_sum($fare), 'total' => array_sum($fare)]);
            $o->taxiOrder()->create(['vehicle_type_id' => $kind, 'pickup_latitude' => $a, 'pickup_longitude' => $b, 'pickup_address' => $from, 'dropoff_latitude' => $c, 'dropoff_longitude' => $d, 'dropoff_address' => $to,
                'base_fare' => $fare[0], 'distance_fare' => $fare[1], 'time_fare' => $fare[2], 'trip_distance' => $km, 'trip_time' => $min]);
            foreach (['pending', 'preparing', 'ready', 'enroute', 'delivered'] as $k => $name) {
                $o->statuses()->create(['name' => $name])->forceFill(['created_at' => $at->copy()->addMinutes($k * 6)])->saveQuietly();
            }
            $o->forceFill(['created_at' => $at, 'updated_at' => $at])->saveQuietly();
        }
        $this->money($driver, 38);
        app(WalletService::class)->credit($driver, 25, 'Sample top-up');
    }

    /** One finished order for every day of the last week, so the chart of the shop has bars. */
    private function sales(): void
    {
        foreach (['commerce', 'food', 'grocery', 'pharmacy', 'booking', 'service', 'parcel'] as $k => $slug) {
            $v = $this->shop($slug);
            $boss = $v?->managers()->orderBy('id')->first();
            if (! $boss) {
                continue;
            }
            $list = $v->services()->exists() ? $v->services()->orderBy('id')->get() : $v->products()->orderBy('id')->get();
            foreach ($list->isEmpty() ? [] : range(6, 0) as $day) {
                $x = $list[($day * 3 + $k) % $list->count()];
                $this->order($this->people[($day + $k) % count($this->people)], $v, [[$x, 1 + $day % 3]], 'delivered', now()->subDays($day)->startOfDay()->addMinutes(5 + $k));
            }
            $this->money($boss, 180 + $k * 25);
        }
    }

    private function visits(User $customer): void
    {
        $why = ['Headache for three days', 'Yearly check-up', 'Follow-up after the last visit', 'Fever and a sore throat', 'Questions about my medicine', 'Blood pressure control', 'Pain in the knee', 'Result of the blood test'];
        foreach (['doctor', 'doctor.heart', 'doctor.child', 'doctor.skin'] as $k => $mail) {
            $d = Models\DocDoctor::whereHas('user', fn ($u) => $u->where('email', "{$mail}@superapp.test"))->first();
            // [status, day from today, which slot, paid in the app]
            foreach ($d ? [[DocAppointment::NEW, 1, 1, false], [DocAppointment::NEW, 2, 3, false], [DocAppointment::ACCEPTED, 0, 10, false], [DocAppointment::ACCEPTED, 1, 6, true], [DocAppointment::ACCEPTED, 3, 2, false], [DocAppointment::COMPLETED, -1, 2, true], [DocAppointment::COMPLETED, -3, 5, false], [DocAppointment::COMPLETED, -6, 8, true], [DocAppointment::CANCELLED, -2, 4, false], [DocAppointment::ABSENT, -4, 1, false]] : [] as $i => [$status, $day, $slot, $online]) {
                $date = today()->addDays($day);
                $s = $this->slot($d->schedules()->where('day', $date->dayOfWeekIso - 1)->orderBy('start_time')->get(), $slot);
                if (! $s || AppointmentDesk::taken($day >= 0 ? app(AppointmentDesk::class)->busy($d, $date->toDateString()) : [], max($date, today()->addDay())->toDateString(), ...$s)) {
                    continue;
                }
                $who = $this->people[($i + $k * 3) % count($this->people)];
                $done = $status === DocAppointment::COMPLETED;
                $this->book($d, DocAppointment::class, $who, $date, $s, $status, ['fee' => $d->fee, 'phone' => (string) $who->phone, 'description' => $why[($i + $k) % 8].' (sample)', 'payment_type' => $online ? 'online' : 'COD', 'is_paid' => $online, 'settled' => $online && $done ? 'paid_out' : null]);
                $online && $done && app(WalletService::class)->credit($d->user, $d->fee, 'Sample appointment');
            }
        }
    }

    private function cases(User $customer): void
    {
        $why = ['Please check my rental contract', 'How do I register a company?', 'My neighbour built over the border', 'I have received a letter from the court', 'Questions about a will', 'The buyer does not pay'];
        foreach (['lawyer', 'lawyer.business', 'lawyer.property', 'lawyer.criminal'] as $k => $mail) {
            $l = Models\ConLawyer::whereHas('user', fn ($u) => $u->where('email', "{$mail}@superapp.test"))->first();
            if ($l && str_starts_with((string) $l->first_name, 'Demo')) {
                [$first, $last] = explode(' ', $l->user->name, 2) + [1 => ''];
                $l->update(['first_name' => $first, 'last_name' => $last]);
                $l->user->photo ?: $l->user->update(['photo' => $l->image]);
            }
            foreach ($l ? [[ConAppointment::NEW, 1, 1, 1], [ConAppointment::NEW, 2, 2, 2], [ConAppointment::NEW, 0, 0, 3], [ConAppointment::ACCEPTED, 1, 4, 1], [ConAppointment::ACCEPTED, 3, 1, 2], [ConAppointment::COMPLETED, -1, 2, 1], [ConAppointment::COMPLETED, -4, 3, 2], [ConAppointment::COMPLETED, -8, 0, 3], [ConAppointment::REJECTED, -2, 0, 1]] : [] as $i => [$status, $day, $slot, $type]) {
                $date = today()->addDays($day);
                $rows = $l->schedules()->where('type', $type)->when($type !== 3, fn ($q) => $q->where('day', $date->dayOfWeekIso - 1))->orderBy('start_time')->get();
                $s = $type === 3 ? [null, null] : $this->slot($rows, $slot);
                if (! $s || $rows->isEmpty() || ($type !== 3 && $day >= 0 && AppointmentDesk::taken(app(AppointmentDesk::class)->busy($l, $date->toDateString()), max($date, today()->addDay())->toDateString(), ...$s))) {
                    continue;
                }
                $done = $status === ConAppointment::COMPLETED;
                $fee = $rows[0]->fee;
                $this->book($l, ConAppointment::class, $this->people[($i + $k * 2) % count($this->people)], $date, $s, $status, ['type' => $type, 'fee' => $fee, 'question' => $why[($i + $k) % 6].' (sample)', 'is_paid' => $done, 'settled' => $done ? 'paid_out' : null]);
                $done && app(WalletService::class)->credit($l->user, $fee, 'Sample appointment');
            }
        }
    }

    /** @return array{int, int}|null */
    private function slot($rows, int $n): ?array
    {
        $all = $rows->flatMap(fn ($r) => array_map(fn ($m) => [$m, $m + $r->duration], AppointmentDesk::cut($r->start_time, $r->end_time, $r->duration)))->values();

        return $all->isEmpty() ? null : $all[$n % $all->count()];
    }

    private function book($person, string $class, User $who, Carbon $date, array $s, int $status, array $data): void
    {
        $free = in_array($status, $class::FREED, true) || $s[0] === null;
        $person->appointments()->create($data + ['customer_id' => $who->id, 'date' => $date->toDateString(), 'start_min' => $s[0], 'end_min' => $s[1], 'status' => $status, 'slot_key' => $free ? null : $person->id.'|'.$date->toDateString().'|'.$s[0]])
            ->forceFill(['created_at' => min($date->copy()->subDays(2), now()->subHour())])->saveQuietly();
    }
}
