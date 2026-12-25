<?php

namespace Database\Seeders\Apps;

use App\Models\ConAppointment;
use App\Models\ConCategory;
use App\Models\ConFirm;
use App\Models\ConLawyer;
use App\Models\ConMainCategory;
use App\Models\ConPost;
use App\Models\ConSchedule;
use App\Models\User;
use App\Services\AppointmentDesk;
use Database\Seeders\Art;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/**
 * Made-up lawyers for local testing. Never runs in production.
 * lawyer@superapp.test signs in as a lawyer, with the demo password from DemoSeeder.
 */
class ConsultingSeeder extends Seeder
{
    public function run(AppointmentDesk $desk): void
    {
        $customer = User::where('email', 'customer@superapp.test')->first();
        if (! $customer || ConLawyer::exists()) {
            return;
        }
        $c = [];
        foreach (['family' => ['Family', ['Divorce', 'Child custody']], 'business' => ['Business', ['Company setup', 'Contracts']], 'property' => ['Property', ['Buying and selling', 'Rent']], 'criminal' => ['Criminal', ['Defence', 'Bail']]] as $art => [$name, $items]) {
            $main = ConMainCategory::create(['name' => $name, 'icon' => $this->picture("con-{$art}", 'lawyer-category')]);
            $c[$art] = collect($items)->map(fn ($x) => ConCategory::create(['con_main_category_id' => $main->id, 'name' => $x, 'slug' => Str::slug($x)])->id)->all();
        }
        $firms = [];
        foreach ([['City Law', 'con-firm1'], ['Fair Counsel', 'con-firm2']] as [$name, $art]) {
            $firms[] = ConFirm::create(['name' => $name, 'slug' => Str::slug($name), 'description' => 'Demo law firm. Change it in the admin panel.', 'address' => 'Mall Road, Lahore', 'image' => $this->picture($art, 'law-firm'), 'is_featured' => true])->id;
        }
        $rows = [
            ['Demo Lawyer One', 'lawyer@superapp.test', 'family', 0, 30], ['Demo Lawyer Two', 'lawyer.business@superapp.test', 'business', 0, 50],
            ['Demo Lawyer Three', 'lawyer.property@superapp.test', 'property', 1, 35], ['Demo Lawyer Four', 'lawyer.criminal@superapp.test', 'criminal', 1, 45],
        ];
        foreach ($rows as $i => [$name, $email, $kind, $firm, $fee]) {
            $n = $i + 1;
            $user = User::firstOrCreate(['email' => $email], ['name' => $name, 'phone' => "+92300000050{$n}", 'role' => 'client', 'type' => 'lawyer', 'is_active' => true, 'password' => $customer->password]);
            $lawyer = ConLawyer::create(['user_id' => $user->id, 'con_firm_id' => $firms[$firm], 'description' => 'Demo lawyer. Change this page in the admin panel or in the app.', 'address_line_1' => 'Mall Road', 'address_line_2' => 'Lahore', 'zip_code' => '54000', 'image' => $this->picture("con-person{$n}", 'lawyer-image'), 'is_featured' => $i < 3]);
            $lawyer->categories()->attach($c[$kind]);
            foreach (range(0, 6) as $day) {
                $lawyer->schedules()->create(['type' => 1, 'day' => $day, 'start_time' => '10:00', 'end_time' => '13:00', 'duration' => 30, 'fee' => $fee]);
                $lawyer->schedules()->create(['type' => 2, 'day' => $day, 'start_time' => '15:00', 'end_time' => '18:00', 'duration' => 30, 'fee' => $fee - 10]);
            }
            $lawyer->schedules()->create(['type' => ConSchedule::CHAT, 'fee' => $fee - 15]);
            $lawyer->reviews()->create(['user_id' => $customer->id, 'rating' => 5 - $i % 2, 'comment' => 'Demo review: clear advice.']);
        }
        // Without a fee, so the demo wallet stays as it was.
        $lawyer = ConLawyer::whereHas('user', fn ($u) => $u->where('email', 'lawyer@superapp.test'))->first();
        $desk->reserve($lawyer, today()->addDay()->toDateString(), 600, 630, ['customer_id' => $customer->id, 'type' => 1, 'question' => 'Demo question', 'fee' => 0, 'is_paid' => true]);
        $lawyer->appointments()->create(['customer_id' => $customer->id, 'type' => ConSchedule::CHAT, 'date' => today()->subDays(4)->toDateString(), 'status' => ConAppointment::COMPLETED, 'question' => 'Demo question', 'fee' => 0, 'is_paid' => true, 'settled' => 'paid_out']);
        foreach ([['What to bring to your first meeting', 'con-post1'], ['Five things to check before you sign', 'con-post2']] as [$name, $art]) {
            ConPost::create(['con_lawyer_id' => $lawyer->id, 'name' => $name, 'description' => 'Demo post. Write your own in the admin panel.', 'image' => $this->picture($art, 'lawyer-post')]);
        }
    }

    private function picture(string $art, string $folder): string
    {
        Storage::disk('public')->put($path = "{$folder}/".Art::name($art), Art::read($art));

        return $path;
    }
}
