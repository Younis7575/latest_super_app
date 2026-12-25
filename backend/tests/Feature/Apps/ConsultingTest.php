<?php

namespace Tests\Feature\Apps;

use App\Filament\Resources\ConAppointmentResource\Pages\ManageConAppointments;
use App\Filament\Resources\ConLawyerResource\Pages\ManageConLawyers;
use App\Filament\Resources\DocAppointmentResource\Pages\ManageDocAppointments;
use App\Models\ConAppointment;
use App\Models\ConLawyer;
use App\Models\DocAppointment;
use App\Models\User;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use Tests\TestCase;

class ConsultingTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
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

    private function lawyer(string $email = 'lawyer@superapp.test'): ConLawyer
    {
        return ConLawyer::whereHas('user', fn ($u) => $u->where('email', $email))->first();
    }

    private function balance(string $email): float
    {
        return (float) User::where('email', $email)->first()->wallet->balance;
    }

    private function slots(int $type = 1)
    {
        $when = rawurlencode(today()->addDays(2)->format('Y-m-d H:i:s').'.000');

        return $this->getJson("/api/lawyers/profile/{$this->lawyer()->user_name}/book_appointment?appointment_type_id={$type}&date={$when}")->assertOk();
    }

    private function book(int $slot, int $type = 1, array $more = [])
    {
        return $this->postJson('/api/customers/book_appointment', $more + ['lawyer_id' => $this->lawyer()->id, 'question' => 'secret case', 'appointment_type_id' => $type, 'date' => today()->addDays(2)->toDateString(), 'appointment_schedule_id' => $slot, 'appointment_type' => 'video', 'fee' => 0]);
    }

    public function test_lists(): void
    {
        $all = $this->postJson('/api/filter_lawyers?page=1')->assertOk()->assertJsonPath('success', true)->assertJsonCount(4, 'data.data')->assertJsonPath('data.data.0.image', 'con-person1.jpg')->assertJsonPath('data.meta.current_page', 1);
        $this->assertSame('', $all->json('data.data.0.lawyer_settings.facebook_url'));
        $this->getJson('/api/featured_lawyers?limit=10')->assertJsonCount(3, 'data')->assertJsonPath('data.0.image', '/storage/lawyer-image/con-person1.jpg');
        $this->getJson('/api/top_rated_lawyers?limit=2')->assertJsonCount(2, 'data')->assertJsonPath('data.0.rating', 5);
        $slug = $this->getJson('/api/lawyer_main_categories_with_childrens')->assertJsonCount(4, 'data')->assertJsonPath('data.0.icon', 'con-family.png')->json('data.0.categories.0.slug');
        $path = $this->postJson("/api/filter_lawyers?lawyer_category={$slug}")->assertJsonCount(1, 'data.data')->json('data.meta.path');
        $this->postJson($path, ['page' => 2, 'perPage' => 15])->assertJsonCount(0, 'data.data')->assertJsonPath('data.meta.current_page', 2);
        $firm = $this->postJson('/api/filter_law_firms?page=1')->assertJsonCount(2, 'data.data')->assertJsonCount(2, 'data.data.0.law_firm_lawyers')->json('data.data.0');
        $this->postJson('/api/filter_law_firm_reviews/'.$firm['user_name'])->assertJsonCount(2, 'data.data');
        $this->postJson('/api/filter_lawyer_reviews/'.$this->lawyer()->user_name)->assertJsonPath('data.data.0.customer.name', 'Demo Customer');
        $this->postJson('/api/filter_lawyer_podcasts/x')->assertJsonCount(0, 'data.data');
        $this->postJson('/api/filter_posts?page=1')->assertJsonCount(2, 'data.data');
        $this->getJson('/api/company_page/privacy')->assertOk()->assertJsonStructure(['data' => ['description']]);
        $this->getJson('/api/lawyers/profile/'.$this->lawyer()->user_name.'/appointment_types')->assertJsonCount(3, 'data');
        $this->lawyer()->user->update(['is_active' => false]);
        $this->postJson('/api/filter_lawyers')->assertJsonCount(3, 'data.data');

        Route::middleware('web')->group(base_path('routes/apps-web-consulting.php'));
        Storage::disk('public')->put('law-firm/f.png', 'FIRM');
        $this->assertSame('FIRM', $this->get('/assets/uploads/Law_firm/image//storage/law-firm/f.png')->assertOk()->streamedContent());
    }

    public function test_booking_money_and_answers(): void
    {
        $slot = $this->slots()->assertJsonCount(6, 'data.schedule.schedule_slots')->json('data.schedule.schedule_slots.0.id');
        $this->book($slot)->assertUnauthorized();
        $before = $this->balance('customer@superapp.test');
        $id = $this->as('customer@superapp.test')->book($slot)->assertOk()->assertJsonPath('data.appointment_status_name', 'Pending')->assertJsonPath('data.fee', 30)->json('data.id');
        $this->assertSame($before - 30, $this->balance('customer@superapp.test'));
        $this->assertStringNotContainsString('secret', DB::table('con_appointments')->where('id', $id)->value('question'));
        $this->slots()->assertJsonCount(5, 'data.schedule.schedule_slots');
        $this->book($slot)->assertStatus(409);
        $this->book(77)->assertStatus(422);
        $this->book($slot + 1)->assertStatus(422);
        $this->as('lawyer@superapp.test')->book($slot + 30)->assertStatus(422);

        // No money: nothing is booked and the time stays free.
        $this->as('lawyer.business@superapp.test')->book($slot + 30)->assertStatus(400)->assertJsonPath('message', 'Insufficient wallet balance');
        $this->slots()->assertJsonCount(5, 'data.schedule.schedule_slots');

        $this->as('customer@superapp.test')->getJson('/api/customers/get_filter_appointment_logs?page=1')->assertJsonPath('data.data.0.question', 'secret case')->assertJsonCount(3, 'data.data');
        $this->as('driver@gmail.com')->postJson('/api/customers/get_filter_appointment_logs', ['page' => 1])->assertJsonCount(0, 'data.data');
        $this->getJson('/api/lawyers/get_filter_appointment_logs')->assertForbidden();
        $this->as('lawyer.business@superapp.test')->postJson("/api/lawyers/update_appointment_status/{$id}", ['appointment_status_code' => 2])->assertNotFound();
        $this->as('lawyer@superapp.test')->getJson('/api/lawyers/get_filter_appointment_logs?page=1')->assertJsonPath('data.data.0.customer_name', 'Demo Customer');
        $this->postJson("/api/lawyers/update_appointment_status/{$id}", ['appointment_status_code' => 3])->assertOk()->assertJsonPath('success', true);
        $this->postJson("/api/lawyers/update_appointment_status/{$id}", ['appointment_status_code' => 2])->assertStatus(409);
        $this->assertSame($before, $this->balance('customer@superapp.test'));

        $id = $this->as('customer@superapp.test')->book($slot)->assertOk()->json('data.id');
        $this->as('lawyer@superapp.test')->postJson("/api/lawyers/update_appointment_status/{$id}", ['appointment_status_code' => 2])->assertOk();
        $this->postJson("/api/lawyers/update_appointment_status/{$id}", ['appointment_status_code' => 5])->assertStatus(422);
        $this->travel(3)->days();
        $this->postJson("/api/lawyers/update_appointment_status/{$id}", ['appointment_status_code' => 5])->assertOk();
        $this->assertSame(30.0, $this->balance('lawyer@superapp.test'));
        $this->as('customer@superapp.test')->postJson('/api/customers/book_appointment', ['lawyer_id' => $this->lawyer()->id, 'question' => 'q', 'appointment_type_id' => 3, 'date' => today()->toDateString()])->assertOk()->assertJsonPath('data.fee', 15);
    }

    public function test_the_lawyers_own_page(): void
    {
        $this->as('lawyer@superapp.test')->getJson('/api/lawyers/api_appointment_schedules?appointment_type_id=1&is_schedule_required=1')->assertOk()->assertJsonCount(7, 'data')->assertJsonCount(6, 'data.monday.schedule_slots');
        $body = ['appointment_type_id' => 1, 'is_schedule_required' => 1, 'selected_days' => ['monday', 'friday'], 'start_time' => '9:00 AM', 'end_time' => '11:00 AM', 'fee' => '25', 'interval' => '60', 'generated_slots' => ['monday' => []]];
        $this->postJson('/api/lawyers/save_appointment_schedules', $body)->assertOk();
        $this->getJson('/api/lawyers/api_appointment_schedules?appointment_type_id=1')->assertJsonCount(2, 'data')->assertJsonPath('data.friday.schedule_slots.1.start_time', '10:00 AM')->assertJsonPath('data.friday.fee', 25);
        $this->postJson('/api/lawyers/save_appointment_schedules', ['end_time' => '8:00 AM'] + $body)->assertStatus(422);
        $this->postJson('/api/lawyers/save_appointment_schedules', ['appointment_type_id' => 3, 'is_schedule_required' => 0, 'appointment_type' => 'chat', 'fee' => '12'])->assertOk();
        $this->assertSame(1, $this->lawyer()->schedules()->where('type', 3)->count());

        $form = ['logged-in-as' => 'lawyer', 'first_name' => 'New', 'last_name' => 'Name', 'user_name' => 'new-name', 'description' => 'd', 'address_line_1' => 'a', 'address_line_2' => 'b', 'zip_code' => '1', 'lawyer_categories' => [1]];
        $this->post('/api/customers/update_general_info', $form + ['image' => UploadedFile::fake()->image('a.jpg'), 'icon' => UploadedFile::fake()->image('a.jpg')])->assertOk()->assertJsonPath('success', true);
        $this->postJson('/api/customers/update_general_info', ['user_name' => $this->lawyer('lawyer.business@superapp.test')->user_name] + $form)->assertStatus(422);
        $this->getJson('/api/auth/user?login_as=lawyer')->assertJsonPath('data.login_info.user_name', 'new-name');
        $this->as('customer@superapp.test')->postJson('/api/customers/update_general_info', $form)->assertForbidden();
        $this->postJson('/api/lawyers/save_appointment_schedules', $body)->assertForbidden();
        $new = User::create(['name' => 'Fresh', 'email' => 'fresh@superapp.test', 'phone' => '+923000009998', 'password' => 'secret-word', 'role' => 'client', 'type' => 'lawyer']);
        $this->as($new->email)->getJson('/api/lawyers/get_filter_appointment_logs?page=1')->assertOk()->assertJsonCount(0, 'data.data');
    }

    public function test_admin_manages_both_without_reading_private_text(): void
    {
        $admin = User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin'])->fresh();
        $slot = $this->slots()->json('data.schedule.schedule_slots.0.id');
        $before = $this->balance('customer@superapp.test');
        $id = $this->as('customer@superapp.test')->book($slot)->json('data.id');
        $this->actingAs($admin);
        Livewire::test(ManageConAppointments::class)->assertDontSee('secret case')->callAction(TestAction::make('cancel')->table(ConAppointment::find($id)))->assertHasNoActionErrors();
        $this->assertSame(ConAppointment::REJECTED, ConAppointment::find($id)->status);
        $this->assertSame($before, $this->balance('customer@superapp.test'));
        $visit = DocAppointment::where('status', 1)->first();
        Livewire::test(ManageDocAppointments::class)->assertDontSee('Demo appointment')->callAction(TestAction::make('accept')->table($visit));
        $this->assertSame(DocAppointment::ACCEPTED, $visit->fresh()->status);

        $row = ['type' => 1, 'day' => 0, 'fee' => 10, 'start_time' => '09:00', 'end_time' => '10:00', 'duration' => 30];
        Livewire::test(ManageConLawyers::class)->callAction(TestAction::make('edit')->table($this->lawyer()), ['schedules' => [$row, $row]])->assertHasActionErrors(['schedules']);
        Livewire::test(ManageConLawyers::class)->callAction(TestAction::make('edit')->table($this->lawyer()), ['schedules' => [$row, ['type' => 3, 'fee' => 5]]])->assertHasNoActionErrors();
        $this->assertSame(2, $this->lawyer()->schedules()->count());
    }
}
