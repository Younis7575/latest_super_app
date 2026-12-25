<?php

namespace Database\Seeders\Apps;

use App\Models\DocAppointment;
use App\Models\DocDoctor;
use App\Models\DocSpeciality;
use App\Models\User;
use App\Services\AppointmentDesk;
use Database\Seeders\Art;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;

/**
 * Made-up doctors for local testing. Never runs in production.
 * doctor@superapp.test signs in as a doctor, with the demo password from DemoSeeder.
 */
class DoctorSeeder extends Seeder
{
    public function run(AppointmentDesk $desk): void
    {
        $customer = User::where('email', 'customer@superapp.test')->first();
        if (! $customer || DocDoctor::exists()) {
            return;
        }
        $s = [];
        foreach (['general' => 'General Medicine', 'heart' => 'Heart', 'child' => 'Children', 'skin' => 'Skin', 'teeth' => 'Teeth'] as $art => $name) {
            $s[$art] = DocSpeciality::firstOrCreate(['name' => $name], ['icon' => $this->picture("doc-{$art}", 'doctor-speciality')])->id;
        }
        $rows = [
            ['Dr. Demo General', 'doctor@superapp.test', 'general', 20, 31.5204, 74.3587],
            ['Dr. Demo Heart', 'doctor.heart@superapp.test', 'heart', 40, 31.5310, 74.3430],
            ['Dr. Demo Children', 'doctor.child@superapp.test', 'child', 25, 31.4920, 74.3010],
            ['Dr. Demo Skin', 'doctor.skin@superapp.test', 'skin', 30, 31.4700, 74.4110],
        ];
        foreach ($rows as $i => [$name, $email, $kind, $fee, $lat, $lon]) {
            $n = $i + 1;
            $user = User::firstOrCreate(['email' => $email], ['name' => $name, 'phone' => "+92300000040{$n}", 'role' => 'client', 'type' => 'doctor', 'is_active' => true, 'password' => $customer->password]);
            $doctor = DocDoctor::create([
                'user_id' => $user->id, 'doc_speciality_id' => $s[$kind], 'image' => $this->picture("doc-person{$n}", 'doctor'), 'about' => 'Demo doctor. Change this page in the admin panel or in the app.',
                'services' => 'Consultation, check-up', 'healthcare' => 'Walk-in and booked visits', 'working_time' => '9:00 to 17:00, every day', 'address' => 'Gulberg, Lahore', 'lat' => $lat, 'lon' => $lon, 'fee' => $fee,
            ]);
            foreach (range(0, 6) as $day) {
                $doctor->schedules()->create(['day' => $day, 'start_time' => '09:00', 'end_time' => '12:00', 'duration' => 30]);
                $doctor->schedules()->create(['day' => $day, 'start_time' => '14:00', 'end_time' => '17:00', 'duration' => 30]);
            }
        }
        $doctor = DocDoctor::whereHas('user', fn ($u) => $u->where('email', 'doctor@superapp.test'))->first();
        $visit = ['customer_id' => $customer->id, 'phone' => $customer->phone, 'fee' => $doctor->fee, 'payment_type' => 'COD'];
        $desk->reserve($doctor, today()->addDay()->toDateString(), 600, 630, $visit + ['description' => 'Demo appointment']);
        $doctor->appointments()->create($visit + ['date' => today()->subDays(3)->toDateString(), 'start_min' => 600, 'end_min' => 630, 'status' => DocAppointment::COMPLETED, 'description' => 'Demo visit']);
        $doctor->reviews()->create(['user_id' => $customer->id, 'rating' => 5, 'description' => 'Demo review: kind and on time.']);
    }

    private function picture(string $art, string $folder): string
    {
        Storage::disk('public')->put($path = "{$folder}/".Art::name($art), Art::read($art));

        return $path;
    }
}
