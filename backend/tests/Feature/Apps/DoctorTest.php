<?php

namespace Tests\Feature\Apps;

use App\Models\DocAppointment;
use App\Models\DocDoctor;
use App\Models\User;
use App\Services\AppointmentDesk;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpKernel\Exception\HttpException;
use Tests\TestCase;

class DoctorTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        Storage::fake('local');
        cache()->flush();
        $this->travelTo(today()->setTime(8, 0));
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

    private function doctor(string $email = 'doctor@superapp.test'): DocDoctor
    {
        return DocDoctor::whereHas('user', fn ($u) => $u->where('email', $email))->first();
    }

    private function balance(string $email): float
    {
        return (float) User::where('email', $email)->first()->wallet->balance;
    }

    /** Books the n-th slot two days from now, the way the app does. */
    private function book(int $n = 0, array $more = [])
    {
        $d = $this->doctor();
        $date = today()->addDays(2)->toDateString();
        $slot = $this->getJson("/api/getslot?doctor_id={$d->id}&date={$date}")->json("data.0.slottime.{$n}");

        return $this->post('/api/bookappointment', $more + ['user_id' => 1, 'doctor_id' => $d->id, 'date' => $date, 'slot_id' => $slot['id'], 'slot_name' => $slot['name'], 'consultation_fees' => '0.01', 'payment_method_nonce' => '', 'stripeToken' => '', 'payment_type' => 'COD', 'phone' => '0300', 'user_description' => 'private pain']);
    }

    public function test_finding_a_doctor(): void
    {
        $this->getJson('/api/data_list?user_id=1')->assertOk()->assertJsonPath('status', 1)->assertJsonCount(0, 'data.appointment')->assertJsonPath('data.speciality.0.icon', 'doc-child.png');
        $this->as('customer@superapp.test')->getJson('/api/data_list?user_id=99')->assertJsonCount(1, 'data.appointment')->assertJsonPath('data.appointment.0.doctorls.name', 'Dr. Demo General')->assertJsonPath('data.appointment.0.doctorls.consultation_fees', '20');
        $this->flushHeaders();
        $s = $this->getJson('/api/getspeciality')->assertOk()->assertJsonPath('success', '1')->assertJsonPath('data.0.total_doctors', 1)->json('data.0.id');
        $this->getJson("/api/getlistofdoctorbyspecialty?department_id={$s}&lat=0&lon=0")->assertJsonCount(1, 'data.data')->assertJsonPath('data.data.0.department_name', 'Children');
        $this->getJson('/api/nearbydoctor?lat=null&lon=null')->assertJsonPath('status', 1)->assertJsonCount(4, 'data.data');
        $this->getJson('/api/nearbydoctor?lat=31.47&lon=74.411')->assertJsonPath('data.data.0.name', 'Dr. Demo Skin');
        $found = $this->getJson('/api/searchdoctor?term=heart')->assertJsonCount(1, 'data.data')->assertJsonPath('status', 1);
        $this->assertStringContainsString('?page=2', last($found->json('data.links'))['url']);
        $id = $this->doctor()->id;
        $v = $this->getJson("/api/viewdoctor?doctor_id={$id}")->assertOk()->assertJsonPath('data.total_review', 1)->assertJsonPath('data.password', '')->assertJsonPath('data.email', '');
        $this->assertIsString($v->json('data.lat'));
        $this->getJson("/api/reviewlistbydoctor?doctor_id={$id}")->assertJsonPath('success', 1)->assertJsonCount(1, 'data');
        $this->getJson('/api/about')->assertOk();
        // An account that waits for approval is not shown.
        $this->doctor()->user->update(['is_active' => false]);
        $this->getJson("/api/viewdoctor?doctor_id={$id}")->assertNotFound();
        $this->getJson('/api/nearbydoctor')->assertJsonCount(3, 'data.data');
    }

    public function test_a_time_is_sold_once(): void
    {
        $this->book()->assertOk()->assertJsonPath('success', '3');
        $id = $this->as('customer@superapp.test')->book()->assertOk()->assertJsonPath('success', '1')->json('data');
        $a = DocAppointment::find($id);
        $this->assertSame(20.0, $a->fee);
        $this->assertSame('customer@superapp.test', $a->customer->email);
        $this->assertStringNotContainsString('pain', DB::table('doc_appointments')->where('id', $id)->value('description'));

        $d = $this->doctor();
        $date = $a->date->toDateString();
        $this->getJson("/api/getslot?doctor_id={$d->id}&date={$date}")->assertJsonPath('data.0.slottime.0.is_book', '1')->assertJsonPath('data.0.slottime.1.is_book', '0');
        $this->as('driver@gmail.com')->book()->assertOk()->assertJsonPath('success', 0)->assertJsonStructure(['register']);
        $this->as('doctor@superapp.test')->book(1)->assertJsonPath('success', 0);
        $this->as('driver@gmail.com')->book(1, ['slot_id' => 12345])->assertJsonPath('success', 0);
        $this->book(1, ['date' => today()->subDay()->toDateString()])->assertJsonPath('success', 0);
        $this->expectException(HttpException::class);
        app(AppointmentDesk::class)->reserve($d, $date, $a->start_min + 10, $a->end_min + 10, ['customer_id' => 1, 'fee' => 1]);
    }

    public function test_only_the_two_people_read_an_appointment(): void
    {
        $id = $this->as('customer@superapp.test')->book()->json('data');
        $this->getJson("/api/appointmentdetail?id={$id}&type=1")->assertOk()->assertJsonPath('success', 1)->assertJsonPath('data.description', 'private pain')->assertJsonPath('data.status', 1)->assertJsonPath('data.device_token', []);
        $this->getJson('/api/usersuappointment?user_id=5')->assertJsonPath('success', '1')->assertJsonCount(2, 'data.data');
        $this->getJson('/api/userspastappointment?user_id=5')->assertJsonCount(1, 'data.data')->assertJsonPath('data.data.0.status', 'Completed');
        $this->as('doctor@superapp.test')->getJson("/api/appointmentdetail?id={$id}&type=2")->assertJsonPath('data.user_name', 'Demo Customer');
        $this->getJson('/api/doctoruappointment?doctor_id=1')->assertJsonPath('success', '1')->assertJsonCount(2, 'data.data');
        $this->getJson('/api/doctorpastappointment?doctor_id=1')->assertJsonPath('success', 1);
        foreach (['driver@gmail.com', 'doctor.heart@superapp.test'] as $other) {
            $this->as($other)->getJson("/api/appointmentdetail?id={$id}&type=2")->assertNotFound();
        }
        $this->postJson("/api/appointmentstatuschange?app_id={$id}&status=3")->assertJsonPath('success', null);
        $this->as('customer@superapp.test')->postJson("/api/appointmentstatuschange?app_id={$id}&status=3")->assertForbidden();
        $this->getJson('/api/doctordetail?doctor_id=1')->assertForbidden();
        $this->flushHeaders();
        foreach (["appointmentdetail?id={$id}", 'usersuappointment', 'doctoruappointment', 'doctordetail', 'getholiday'] as $path) {
            $this->getJson("/api/{$path}")->assertUnauthorized();
        }
        $this->assertSame(1, DocAppointment::find($id)->status);
    }

    public function test_online_payment_from_the_wallet(): void
    {
        $key = $this->as('customer@superapp.test')->book(0, ['payment_type' => 'online'])->assertJsonPath('success', '1')->json('data');
        $id = (int) $key;
        $this->as('doctor@superapp.test')->getJson('/api/doctoruappointment')->assertJsonCount(1, 'data.data');
        $this->flushHeaders();
        $this->get("/api/stripe-payment?id={$id}&type=1")->assertNotFound();
        $this->post("/api/stripe-payment?id={$id}-x&type=1")->assertNotFound();
        $this->get("/api/stripe-payment?id={$key}&type=1")->assertOk()->assertSee('Pay from wallet')->assertSee('20.00')->assertDontSee('pain');
        $before = $this->balance('customer@superapp.test');
        $this->post("/api/stripe-payment?id={$key}&type=1")->assertRedirect(url('api/payment_success'));
        $this->post("/api/stripe-payment?id={$key}&type=1")->assertRedirect(url('api/payment_failed'));
        $this->get('/api/payment_success')->assertOk();
        $this->assertSame($before - 20, $this->balance('customer@superapp.test'));
        $this->as('customer@superapp.test')->getJson("/api/appointmentdetail?id={$key}&type=1")->assertJsonPath('data.id', $id);

        // Rejected: the money goes back once and the time is free again.
        $this->as('doctor@superapp.test')->postJson("/api/appointmentstatuschange?app_id={$id}&status=5")->assertJsonPath('success', 1);
        $this->postJson("/api/appointmentstatuschange?app_id={$id}&status=5")->assertJsonPath('success', 0);
        $this->assertSame($before, $this->balance('customer@superapp.test'));

        // Completed: the money goes to the doctor.
        $key = $this->as('customer@superapp.test')->book(0, ['payment_type' => 'online'])->assertJsonPath('success', '1')->json('data');
        $this->post("/api/pay_razorpay?id={$key}&type=1")->assertRedirect(url('api/payment_success'));
        $this->as('doctor@superapp.test')->postJson('/api/appointmentstatuschange?app_id='.(int) $key.'&status=3')->assertJsonPath('success', 1);
        $this->postJson('/api/appointmentstatuschange?app_id='.(int) $key.'&status=4')->assertJsonPath('success', 0);
        $this->travel(2)->days();
        $this->post('/api/appointmentstatuschange', ['app_id' => (int) $key, 'status' => 4, 'prescription' => UploadedFile::fake()->create('x.php', 5)])->assertJsonPath('success', 0);
        $this->post('/api/appointmentstatuschange', ['app_id' => (int) $key, 'status' => 4, 'prescription' => UploadedFile::fake()->image('p.jpg')])->assertJsonPath('success', 1);
        $this->assertSame(20.0, $this->balance('doctor@superapp.test'));
        $this->post('/api/income_report', ['doctor_id' => '', 'duration' => 'today'])->assertJsonPath('success', 1)->assertJsonPath('data.total_income', 20);

        // The prescription opens with its signed address only.
        $link = $this->as('customer@superapp.test')->getJson('/api/appointmentdetail?id='.(int) $key)->json('data.prescription');
        $this->flushHeaders();
        $this->get($link)->assertOk();
        $this->get(strtok($link, '?'))->assertForbidden();
        $this->travel(1)->hours();
        $this->get($link)->assertForbidden();
        $this->assertSame([], Storage::disk('public')->files('doctor-prescriptions'));
    }

    public function test_an_unpaid_or_too_dear_booking(): void
    {
        $this->doctor()->update(['fee' => 5000]);
        $key = $this->as('customer@superapp.test')->book(0, ['payment_type' => 'online'])->json('data');
        $this->post("/api/paystack-payment?id={$key}")->assertOk()->assertSee('Insufficient wallet balance');
        $this->assertFalse(DocAppointment::find((int) $key)->is_paid);
        $this->as('driver@gmail.com')->book()->assertJsonPath('success', 0);
        $this->travel(21)->minutes();
        $this->post("/api/paystack-payment?id={$key}")->assertRedirect(url('api/payment_failed'));
        $this->as('driver@gmail.com')->book()->assertJsonPath('success', '1');
    }

    public function test_the_doctors_own_page(): void
    {
        $r = $this->as('doctor@superapp.test')->getJson('/api/doctordetail?doctor_id=1')->assertOk()->assertJsonPath('data.is_subscription', 0)->assertJsonPath('data.email', 'doctor@superapp.test');
        $this->assertIsInt($r->json('data.avgratting'));
        $body = ['name' => 'Dr. New', 'password' => 'hacked123', 'email' => 'x@x.test', 'consultation_fees' => '33.5', 'aboutus' => 'Hi', 'working_time' => '9-5', 'address' => 'Here', 'lat' => '31.5', 'lon' => '74.3', 'phoneno' => '1', 'services' => 'a', 'healthcare' => 'b', 'facebook_url' => '', 'twitter_url' => ''];
        $s = $this->doctor()->doc_speciality_id;
        $save = $this->post('/api/doctoreditprofile', $body + ['department_id' => $s + 1, 'image' => UploadedFile::fake()->image('a.jpg')])->assertOk();
        $this->assertStringStartsWith('text/plain', $save->headers->get('content-type'));
        $this->assertSame('1', json_decode($save->getContent(), true)['success']);
        $d = $this->doctor();
        $this->assertSame([33.5, $s + 1, 'Dr. New'], [$d->fee, $d->doc_speciality_id, $d->user->name]);

        $time = fn (array $t) => json_decode($this->post('/api/doctoreditprofile', $body + ['department_id' => '1', 'image' => 'null', 'time_json' => json_encode(['timing' => $t])])->getContent(), true)['success'];
        $this->assertSame(0, $time(['0' => [['start_time' => '09:00', 'end_time' => '12:00', 'duration' => '30'], ['start_time' => '11:00', 'end_time' => '13:00', 'duration' => '30']]]));
        $this->assertSame(0, $time(['0' => [['start_time' => 'x', 'end_time' => '12:00', 'duration' => '30']]]));
        $this->assertSame('1', $time(['0' => [['start_time' => '9:00 AM', 'end_time' => '10:00 AM', 'duration' => '30']]]));
        $this->assertSame($s + 1, $this->doctor()->doc_speciality_id);
        $this->getJson('/api/getdoctorschedule?doctor_id=1')->assertJsonCount(1, 'data')->assertJsonCount(2, 'data.0.getslotls')->assertJsonPath('data.0.start_time', '09:00');

        $monday = today()->next('Monday')->toDateString();
        $id = $this->doctor()->id;
        $this->getJson("/api/getslot?doctor_id={$id}&date={$monday}")->assertJsonPath('success', '1');
        $this->post('/api/saveholiday', ['doctor_id' => '1', 'id' => '0', 'start_date' => $monday, 'end_date' => $monday, 'description' => 'Trip'])->assertJsonPath('success', 1)->assertJsonPath('start_date', $monday);
        $this->getJson("/api/checkholiday?doctor_id={$id}&date={$monday}")->assertJsonPath('success', '0');
        $this->getJson("/api/getslot?doctor_id={$id}&date={$monday}")->assertJsonPath('success', '0');
        $h = $this->getJson('/api/getholiday?doctor_id=1')->assertJsonCount(1, 'data')->json('data.0.id');
        $this->as('doctor.heart@superapp.test')->getJson("/api/deleteholiday?id={$h}")->assertNotFound();
        $this->as('doctor@superapp.test')->getJson("/api/deleteholiday?id={$h}")->assertJsonPath('success', 1);
        $this->getJson('/api/doctor_subscription_list?doctor_id=1')->assertJsonPath('data.doctors_subscription', []);
    }

    public function test_a_new_doctor_gets_a_page_and_reviews_need_a_visit(): void
    {
        $new = User::create(['name' => 'Dr. Fresh', 'email' => 'fresh@superapp.test', 'phone' => '+923000009999', 'password' => 'secret-word', 'role' => 'client', 'type' => 'doctor']);
        $this->as($new->email)->getJson('/api/doctordetail?doctor_id=1')->assertOk()->assertJsonPath('data.lat', '0')->assertJsonPath('data.name', 'Dr. Fresh');
        $this->as('customer@superapp.test')->post('/api/addreview', ['user_id' => 1, 'rating' => '4.0', 'doc_id' => DocDoctor::for($new)->id, 'description' => 'x'])->assertJsonPath('success', 0);
        $this->post('/api/addreview', ['user_id' => 1, 'rating' => '2.0', 'doc_id' => $this->doctor()->id, 'description' => 'x'])->assertJsonPath('success', 1);
        $this->assertSame(1, $this->doctor()->reviews()->count());
    }

    public function test_pictures(): void
    {
        Route::middleware('web')->group(base_path('routes/apps-web-doctor.php'));
        Storage::disk('public')->put('doctor/a.png', 'DOC');
        Storage::disk('public')->put('doctor-speciality/s.png', 'SPEC');
        $this->assertSame('DOC', $this->get('/api/public/upload/doctors/a.png')->assertOk()->streamedContent());
        $this->assertSame('SPEC', $this->get('/public/upload/services/s.png')->assertOk()->streamedContent());
        $this->assertSame('DOC', $this->get('/assets/uploads/doctor/'.url('storage/doctor/a.png'))->assertOk()->streamedContent());
        $this->get('/api/public/upload/doctors/none.png')->assertOk();
    }
}
