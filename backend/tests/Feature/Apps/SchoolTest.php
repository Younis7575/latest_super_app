<?php

namespace Tests\Feature\Apps;

use App\Filament\Resources\SchoolAttendanceResource\Pages\ManageSchoolAttendances;
use App\Filament\Resources\SchoolExamResource\Pages\ManageSchoolExams;
use App\Filament\Resources\SchoolOnlineExamResource\Pages\ManageSchoolOnlineExams;
use App\Filament\Resources\SchoolSubmissionResource\Pages\ManageSchoolSubmissions;
use App\Models\SchoolAnnouncement;
use App\Models\SchoolAssignment;
use App\Models\SchoolAttempt;
use App\Models\SchoolClass;
use App\Models\SchoolExam;
use App\Models\SchoolFile;
use App\Models\SchoolLesson;
use App\Models\SchoolOnlineExam;
use App\Models\SchoolStudent;
use App\Models\SchoolSubmission;
use App\Models\User;
use Database\Seeders\Apps\SchoolSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Livewire\Livewire;
use Tests\TestCase;

class SchoolTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    private SchoolStudent $s;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        Storage::fake('local');
        $user = User::where('email', 'customer@superapp.test')->first();
        $this->s = SchoolStudent::firstWhere('user_id', $user->id);
        Sanctum::actingAs($user);
    }

    private function ask(string $path, array $q = []): mixed
    {
        return $this->getJson('/api/school/student/'.$path.'?'.http_build_query($q))->assertOk()->assertJson(['error' => false])->json('data');
    }

    private function refused(string $path, array $q = [], ?int $code = null): string
    {
        $j = $this->getJson('/api/school/student/'.$path.'?'.http_build_query($q))->assertOk()->assertJson(['error' => true] + ($code === null ? [] : ['code' => $code]))->json();

        return $j['message'];
    }

    private function send(string $path, array $body, bool $error = false, ?int $code = null): array
    {
        return $this->postJson('/api/school/'.$path, $body)->assertOk()->assertJson(['error' => $error] + ($code === null ? [] : ['code' => $code]))->json();
    }

    private function newcomer(string $email = 'new@superapp.test'): User
    {
        $u = User::create(['name' => 'New Person Here', 'email' => $email, 'phone' => '+92311'.random_int(1000000, 9999999), 'password' => 'secret-pass', 'role' => 'client']);
        Sanctum::actingAs($u->fresh());

        return $u;
    }

    /** Like the Dart models: every named key is there, with exactly this type. */
    private function shape(array $types, array $row): void
    {
        foreach ($types as $key => $type) {
            $this->assertArrayHasKey($key, $row);
            $this->assertSame($type, get_debug_type($row[$key]), $key);
        }
    }

    private const SUBJECT = ['id' => 'int', 'name' => 'string', 'code' => 'string', 'bg_color' => 'string', 'image' => 'string', 'medium_id' => 'int', 'type' => 'string'];

    private const FILE = ['id' => 'int', 'type' => 'string', 'file_name' => 'string', 'file_thumbnail' => 'string', 'file_url' => 'string', 'file_extension' => 'string'];

    public function test_nothing_personal_without_signing_in(): void
    {
        $this->app['auth']->forgetGuards();
        foreach (['student/get-profile-data', 'student/subjects', 'student/attendance', 'student/assignments', 'student/exam-marks', 'student/get-online-exam-list', 'files/1'] as $p) {
            $this->getJson("/api/school/{$p}")->assertUnauthorized();
        }
        $this->getJson('/api/school/sliders')->assertOk()->assertJsonCount(2, 'data');
    }

    public function test_profile_and_parents(): void
    {
        $p = $this->ask('get-profile-data');
        $this->shape(array_fill_keys(['last_name', 'first_name', 'current_address', 'permanent_address', 'email', 'mobile', 'image', 'dob', 'created_at', 'updated_at', 'admission_no', 'caste', 'religion', 'admission_date', 'blood_group', 'height', 'weight', 'class_section_name', 'medium_name', 'category_name'], 'string')
            + array_fill_keys(['id', 'status', 'user_id', 'class_section_id', 'category_id', 'roll_number', 'father_id', 'mother_id', 'guardian_id', 'is_new_admission'], 'int') + ['shift' => 'array'], $p);
        $this->shape(['id' => 'int', 'title' => 'string', 'start_time' => 'string', 'end_time' => 'string'], $p['shift']);
        $this->assertSame('08:00:00', $p['shift']['start_time']);

        $d = $this->ask('parent-details');
        foreach (['mother', 'father', 'guardian'] as $k) {
            $this->shape(array_fill_keys(['gender', 'email', 'mobile', 'image', 'dob', 'occupation', 'first_name', 'last_name', 'current_address', 'permanent_address'], 'string') + ['id' => 'int', 'status' => 'int', 'user_id' => 'int'], $d[$k]);
        }
        $this->s->guardians()->where('relation', 'guardian')->delete();
        $this->assertSame(0, $this->ask('parent-details')['guardian']['id']);
    }

    public function test_a_new_user_gets_a_place_in_the_open_class(): void
    {
        $u = $this->newcomer();
        $this->refused('subjects', [], 110);
        $p = $this->ask('get-profile-data');
        $this->assertSame(['New', 'Person Here', 'Class 8 A', 2], [$p['first_name'], $p['last_name'], $p['class_section_name'], $p['roll_number']]);
        $this->ask('get-profile-data');
        $this->assertSame(1, SchoolStudent::where('user_id', $u->id)->count());

        SchoolClass::query()->update(['is_open' => false]);
        $this->newcomer('other@superapp.test');
        $this->assertStringContainsString('not a student', $this->refused('get-profile-data', [], 110));
        $this->s->update(['is_active' => false]);
        Sanctum::actingAs($this->s->user);
        $this->refused('get-profile-data', [], 110);
    }

    public function test_subjects_and_choosing_electives(): void
    {
        $d = $this->ask('subjects');
        $this->assertCount(6, $d['core_subject']);
        $this->shape(self::SUBJECT, $d['core_subject'][0]['subject']);
        $this->assertSame(['Art'], array_column(array_column($d['elective_subject'], 'subject'), 'name'));
        // Chosen once; changing it is the school's job.
        $g = $this->ask('class-subjects')['elective_subject_group'][0];
        $this->shape(['id' => 'int', 'total_selectable_subjects' => 'int', 'total_subjects' => 'int', 'elective_subjects' => 'array'], $g);
        $ids = array_column(array_column($g['elective_subjects'], 'subject'), 'id');
        $this->send('student/select-subjects', ['subject_group' => [['id' => $g['id'], 'subject_id' => [$ids[1]]]]], true);

        $this->newcomer();
        $this->ask('get-profile-data');
        $this->assertSame([], $this->ask('subjects')['elective_subject']);
        $this->refused('lessons', ['subject_id' => $ids[1]]);
        foreach ([[$ids[0], $ids[1]], [], [$d['core_subject'][0]['subject']['id']], [999999]] as $bad) {
            $this->send('student/select-subjects', ['subject_group' => [['id' => $g['id'], 'subject_id' => $bad]]], true);
        }
        $this->send('student/select-subjects', ['subject_group' => [['id' => $g['id'], 'subject_id' => [$ids[1]]]]]);
        $this->assertSame([$ids[1]], array_column(array_column($this->ask('subjects')['elective_subject'], 'subject'), 'id'));
        $this->assertNotEmpty($this->ask('lessons', ['subject_id' => $ids[1]]));

        SchoolClass::first()->electiveGroups()->delete();
        $this->assertArrayNotHasKey('elective_subject', $this->ask('subjects'));
        $this->assertSame([], $this->ask('class-subjects')['elective_subject_group']);
    }

    public function test_timetable_lessons_topics_and_material(): void
    {
        $t = $this->ask('timetable');
        $this->assertCount(28, $t);
        $this->shape(['start_time' => 'string', 'end_time' => 'string', 'day' => 'int', 'day_name' => 'string', 'subject' => 'array', 'teacher_first_name' => 'string', 'teacher_last_name' => 'string'], $t[0]);
        $this->assertNotContains('Music', array_column(array_column($t, 'subject'), 'name'));

        $maths = $this->ask('subjects')['core_subject'][0]['subject']['id'];
        $l = $this->ask('lessons', ['subject_id' => $maths])[0];
        $this->shape(['id' => 'int', 'name' => 'string', 'description' => 'string', 'class_section_id' => 'int', 'subject_id' => 'int', 'file' => 'array', 'topic' => 'array'], $l);
        $this->shape(self::FILE, $l['file'][0]);
        $topic = $this->ask('lesson-topics', ['lesson_id' => $l['id'], 'topic_id' => $l['topic'][0]['id']]);
        $this->assertSame(['1', '2'], array_column($topic[0]['file'], 'type'));
        $this->assertStringContainsString('youtube', $topic[0]['file'][1]['file_url']);
        $this->refused('lesson-topics', ['lesson_id' => 0, 'topic_id' => $l['topic'][0]['id']]);

        $f = SchoolFile::find($l['file'][0]['id']);
        Storage::disk('local')->put($f->path, 'PDF');
        $this->get($l['file'][0]['file_url'])->assertOk()->assertHeader('X-Content-Type-Options', 'nosniff')->assertDownload('Fractions worksheet.pdf');
    }

    public function test_another_class_stays_closed(): void
    {
        $l = SchoolLesson::with('files', 'topics')->first();
        $a = SchoolAssignment::first();
        $e = SchoolExam::first();
        $x = SchoolOnlineExam::first();
        $mine = SchoolSubmission::with('files')->where('student_id', $this->s->id)->first();
        $quiet = SchoolAnnouncement::whereNotNull('class_id')->whereNull('subject_id')->pluck('id');

        // Same class, somebody else: the class's files, but not my work.
        $this->newcomer('mate@superapp.test');
        $this->ask('get-profile-data');
        Storage::disk('local')->put($l->files[0]->path, 'PDF');
        Storage::disk('local')->put($mine->files[0]->path, 'PDF');
        $this->get("/api/school/files/{$l->files[0]->id}")->assertOk();
        $this->getJson("/api/school/files/{$mine->files[0]->id}")->assertNotFound();
        $this->send('student/delete-assignment-submission', ['assignment_submission_id' => $mine->id], true);
        $this->assertSame([], $this->ask('assignments', ['is_submitted' => 1])['data']);
        $this->assertSame([], $this->ask('exam-marks'));
        $this->assertSame([], $this->ask('attendance', ['month' => now()->month, 'year' => now()->year])['attendance']);
        $this->refused('get-online-exam-result', ['online_exam_id' => SchoolAttempt::first()->online_exam_id]);

        // Another class.
        SchoolClass::query()->update(['is_open' => false]);
        SchoolClass::where('name', 'Class 9')->update(['is_open' => true]);
        $this->newcomer('nine@superapp.test');
        $this->ask('get-profile-data');
        $this->assertSame([], $this->ask('subjects')['core_subject']);
        $this->refused('lessons', ['subject_id' => $l->subject_id]);
        $this->refused('lesson-topics', ['lesson_id' => $l->id, 'topic_id' => $l->topics[0]->id]);
        $this->refused('get-exam-details', ['exam_id' => $e->id]);
        $this->refused('get-online-exam-questions', ['exam_id' => $x->id, 'exam_key' => $x->exam_key]);
        $this->getJson("/api/school/files/{$l->files[0]->id}")->assertNotFound();
        $this->assertSame([], $this->ask('assignments')['data']);
        $this->assertSame([], $this->ask('get-exam-list'));
        $this->assertSame([], $this->ask('get-online-exam-list')['data']);
        $this->assertEmpty($quiet->intersect(array_column($this->ask('announcements', ['type' => 'noticeboard'])['data'], 'id')));
        $this->post('/api/school/student/submit-assignment', ['assignment_id' => $a->id, 'files' => [UploadedFile::fake()->create('a.pdf', 5, 'application/pdf')]])->assertOk()->assertJson(['error' => true]);
    }

    public function test_attendance_holidays_settings_and_announcements(): void
    {
        $last = now()->subMonthNoOverflow();
        $d = $this->ask('attendance', ['month' => $last->month, 'year' => $last->year]);
        $this->shape(['id' => 'int', 'student_id' => 'int', 'session_year_id' => 'int', 'type' => 'int', 'date' => 'string', 'remark' => 'string'], $d['attendance'][0]);
        $this->shape(['id' => 'int', 'name' => 'string', 'default' => 'int', 'start_date' => 'string', 'end_date' => 'string'], $d['session_year']);
        $this->refused('attendance', ['month' => 13, 'year' => 2026]);

        $this->shape(['id' => 'int', 'date' => 'string', 'title' => 'string', 'description' => 'string', 'created_at' => 'string', 'updated_at' => 'string'], $this->getJson('/api/school/holidays')->assertOk()->json('data.0'));
        $a = $this->getJson('/api/school/settings?type=app_settings')->assertOk()->json('data');
        $this->shape(array_fill_keys(['app_link', 'ios_app_link', 'app_version', 'ios_app_version', 'force_app_update', 'app_maintenance', 'school_name', 'school_tagline', 'online_exam_terms_condition', 'online_payment'], 'string') + ['session_year' => 'array'], $a);
        $this->assertStringContainsString('"fees_settings":{}', $this->getJson('/api/school/settings?type=app_settings')->content());
        foreach (['about_us', 'contact_us', 'privacy_policy', 'terms_condition'] as $t) {
            $this->assertStringContainsString('<p>', $this->getJson("/api/school/settings?type={$t}")->assertOk()->json('data'));
        }
        $this->getJson('/api/school/settings?type=school_name')->assertJson(['error' => true]);

        $n = $this->ask('announcements', ['type' => 'noticeboard']);
        $this->assertCount(4, $n['data']);
        $this->shape(['last_page' => 'int', 'current_page' => 'int'], $n);
        $this->shape(['id' => 'int', 'title' => 'string', 'description' => 'string', 'created_at' => 'string', 'file' => 'array'], $n['data'][0]);
        $maths = $this->ask('subjects')['core_subject'][0]['subject']['id'];
        $this->assertSame(['Bring a ruler'], array_column($this->ask('announcements', ['type' => 'subject', 'subject_id' => $maths])['data'], 'title'));
    }

    public function test_assignments_upload_and_undo(): void
    {
        $open = $this->ask('assignments', ['is_submitted' => 0])['data'];
        $this->shape(['id' => 'int', 'class_section_id' => 'int', 'subject_id' => 'int', 'name' => 'string', 'instructions' => 'string', 'due_date' => 'string', 'points' => 'int', 'resubmission' => 'int', 'extra_days_for_resubmission' => 'int', 'session_year_id' => 'int', 'file' => 'array', 'submission' => 'null', 'subject' => 'array', 'created_at' => 'string'], $open[0]);
        $done = $this->ask('assignments', ['is_submitted' => 1])['data'];
        $this->assertCount(4, $done);
        $this->shape(['id' => 'int', 'points' => 'int', 'assignment_id' => 'int', 'student_id' => 'int', 'session_year_id' => 'int', 'feedback' => 'string', 'status' => 'int', 'created_at' => 'string', 'updated_at' => 'string', 'file' => 'array'], $done[0]['submission']);

        $a = SchoolAssignment::where('name', 'Fractions worksheet')->first();
        $go = fn ($a, $files) => $this->post('/api/school/student/submit-assignment', ['assignment_id' => $a->id, 'files' => $files], ['Accept' => 'application/json'])->assertOk()->json();
        $pdf = fn () => UploadedFile::fake()->create('my work.pdf', 50, 'application/pdf');
        foreach ([[], [UploadedFile::fake()->create('run.php', 5, 'text/x-php')], [UploadedFile::fake()->create('page.html', 5, 'text/html')], [UploadedFile::fake()->create('big.pdf', 10300, 'application/pdf')], array_fill(0, 11, $pdf())] as $bad) {
            $this->assertTrue($go($a, $bad)['error']);
        }
        $this->assertSame(0, $a->submissions()->count());

        $j = $go($a, [$pdf(), UploadedFile::fake()->image('page.jpg')]);
        $this->assertFalse($j['error']);
        $this->assertSame([0, 'my work', 'pdf'], [$j['data'][0]['status'], $j['data'][0]['file'][0]['file_name'], $j['data'][0]['file'][0]['file_extension']]);
        $path = SchoolSubmission::find($j['data'][0]['id'])->files[0]->path;
        Storage::disk('local')->assertExists($path);
        Storage::disk('public')->assertMissing($path);
        $this->assertSame(104, $go($a, [$pdf()])['code']);
        $this->send('student/delete-assignment-submission', ['assignment_submission_id' => $j['data'][0]['id']]);
        Storage::disk('local')->assertMissing($path);
        $this->assertSame(0, $a->submissions()->count());

        // Over, marked, or not chosen.
        $this->assertTrue($go(SchoolAssignment::where('name', 'A city by the river')->first(), [$pdf()])['error']);
        $marked = SchoolSubmission::where('status', 1)->first();
        $this->send('student/delete-assignment-submission', ['assignment_submission_id' => $marked->id], true);

        // Rejected work may come again during the extra days, and taking it back leaves it rejected.
        $r = SchoolAssignment::where('name', 'Past tense exercise')->first();
        $j = $go($r, [$pdf()]);
        $this->assertSame(3, $j['data'][0]['status']);
        $this->assertCount(1, $j['data'][0]['file']);
        $this->send('student/delete-assignment-submission', ['assignment_submission_id' => $j['data'][0]['id']]);
        $this->assertSame(2, $r->submissions()->first()->status);
        $this->travel(5)->days();
        $this->assertTrue($go($r, [$pdf()])['error']);
    }

    public function test_exams_marks_and_reports(): void
    {
        $all = $this->ask('get-exam-list', ['status' => 0]);
        $this->assertCount(3, $all);
        $this->shape(['id' => 'int', 'name' => 'string', 'description' => 'string', 'publish' => 'int', 'session_year' => 'string', 'exam_starting_date' => 'string', 'exam_ending_date' => 'string', 'exam_status' => 'string'], $all[0]);
        foreach ([1 => 'Second term exam', 2 => 'Weekly tests', 3 => 'First term exam'] as $status => $name) {
            $this->assertSame([$name], array_column($this->ask('get-exam-list', ['status' => $status]), 'name'));
        }
        $this->shape(['id' => 'int', 'total_marks' => 'int', 'passing_marks' => 'int', 'date' => 'string', 'starting_time' => 'string', 'ending_time' => 'string', 'subject' => 'array'], $this->ask('get-exam-details', ['exam_id' => $all[0]['id']])[0]);

        $m = $this->ask('exam-marks');
        $this->assertCount(1, $m);
        $this->shape(['result_id' => 'int', 'exam_name' => 'string', 'description' => 'string', 'exam_date' => 'string', 'session_year' => 'string', 'total_marks' => 'int', 'obtained_marks' => 'int', 'percentage' => 'string', 'grade' => 'string'], $m[0]['result']);
        $this->assertSame([452, 600, '75.33', 'B'], [$m[0]['result']['obtained_marks'], $m[0]['result']['total_marks'], $m[0]['result']['percentage'], $m[0]['result']['grade']]);
        $this->shape(['subject_name' => 'string', 'subject_type' => 'string', 'total_marks' => 'int', 'obtained_marks' => 'int', 'passing_marks' => 'int', 'grade' => 'string'], $m[0]['exam_marks'][0]);
        $this->assertSame([], $this->ask('exam-marks', ['page' => 2]));
        SchoolExam::query()->update(['is_published' => false]);
        $this->assertSame([], $this->ask('exam-marks'));

        $a = $this->ask('get-assignments-report');
        $this->shape(['assignments' => 'int', 'submitted_assignments' => 'int', 'unsubmitted_assignments' => 'int', 'percentage' => 'string', 'total_obtained_points' => 'string', 'total_points' => 'string'], $a);
        $this->assertSame([8, 4, 4, '43', '50', '86'], [$a['assignments'], $a['submitted_assignments'], $a['unsubmitted_assignments'], $a['total_obtained_points'], $a['total_points'], $a['percentage']]);
        $this->shape(['assignment_id' => 'int', 'assignment_name' => 'string', 'obtained_points' => 'int', 'total_points' => 'int'], $a['submitted_assignment_with_points_data']['data'][0]);
        $e = $this->ask('get-online-exam-report', ['subject_id' => 0]);
        $this->shape(['attempted' => 'int', 'missed_exams' => 'int', 'total_exams' => 'int', 'percentage' => 'string', 'total_obtained_marks' => 'string', 'total_marks' => 'string'], $e);
        $this->assertSame([2, 1, 3], [$e['attempted'], $e['missed_exams'], $e['total_exams']]);
        $this->shape(['online_exam_id' => 'int', 'title' => 'string', 'obtained_marks' => 'string', 'total_marks' => 'string'], $e['exam_list']['data'][0]);
        $this->newcomer();
        $this->ask('get-profile-data');
        $this->assertSame([], $this->ask('get-online-exam-report', ['subject_id' => 0]));
        $this->assertSame('0', $this->ask('get-assignments-report')['percentage']);
    }

    public function test_an_online_exam_from_start_to_result(): void
    {
        $list = $this->ask('get-online-exam-list')['data'];
        $this->assertSame(['Maths quiz', 'English quiz'], array_column($list, 'title'));
        $this->shape(['exam_id' => 'int', 'title' => 'string', 'exam_key' => 'int', 'duration' => 'int', 'start_date' => 'string', 'end_date' => 'string', 'total_marks' => 'string', 'subject' => 'array'], $list[0]);
        $this->assertSame(0, $list[0]['exam_key']);
        $e = SchoolOnlineExam::with('questions.options')->find($list[0]['exam_id']);
        $this->refused('get-online-exam-questions', ['exam_id' => $list[1]['exam_id'], 'exam_key' => 4321], 106);
        $this->refused('get-online-exam-questions', ['exam_id' => $e->id, 'exam_key' => 1]);
        $this->send('student/submit-online-exam-answers', ['online_exam_id' => $e->id, 'answers_data' => []], true);
        $this->assertSame(0, $e->attempts()->count());

        $res = $this->getJson("/api/school/student/get-online-exam-questions?exam_id={$e->id}&exam_key=1234")->assertOk()->assertJson(['error' => false, 'total_marks' => 7, 'total_questions' => 5]);
        $this->shape(['id' => 'int', 'question' => 'string', 'question_type' => 'int', 'image' => 'string', 'note' => 'string', 'marks' => 'int', 'options' => 'array', 'answers' => 'array'], $q = $res->json('data.1'));
        $this->shape(['id' => 'int', 'option' => 'string'], $q['options'][0]);
        $this->assertSame([['id' => 0, 'option_id' => 0, 'answer' => ''], ['id' => 0, 'option_id' => 0, 'answer' => '']], $q['answers']);
        $this->assertStringNotContainsString('correct', $res->content());
        $this->assertEqualsWithDelta(900, $res->json('seconds_left'), 2);

        // Coming back does not give more time.
        $this->travel(5)->minutes();
        $this->assertEqualsWithDelta(600, $this->getJson("/api/school/student/get-online-exam-questions?exam_id={$e->id}&exam_key=1234")->json('seconds_left'), 2);

        $answers = $e->questions->map(fn ($q) => ['question_id' => $q->id, 'option_id' => $q->options->where('is_correct', true)->pluck('id')->all()])->all();
        $answers[0]['option_id'] = $e->questions[0]->options->pluck('id')->all(); // everything ticked is wrong
        $answers[1]['option_id'] = [$answers[1]['option_id'][0]]; // half right is wrong
        $answers[2]['option_id'] = [...$answers[2]['option_id'], $answers[3]['option_id'][0]]; // an option of another question does not count
        $answers[4]['option_id'] = [0]; // left out
        $this->send('student/submit-online-exam-answers', ['online_exam_id' => $e->id, 'answers_data' => $answers]);
        $this->send('student/submit-online-exam-answers', ['online_exam_id' => $e->id, 'answers_data' => $answers], true, 105);
        $this->refused('get-online-exam-questions', ['exam_id' => $e->id, 'exam_key' => 1234], 105);
        $this->assertNotContains('Maths quiz', array_column($this->ask('get-online-exam-list')['data'], 'title'));

        // Nothing about the result before the exam is over for everybody.
        $this->assertStringContainsString('over for everybody', $this->refused('get-online-exam-result', ['online_exam_id' => $e->id]));
        $this->assertNotContains($e->id, array_column($this->ask('get-online-exam-result-list')['data'], 'online_exam_id'));
        $this->travelTo($e->end_at->copy()->addMinute());
        $row = collect($this->ask('get-online-exam-result-list')['data'])->firstWhere('online_exam_id', $e->id);
        $this->shape(['online_exam_id' => 'int', 'title' => 'string', 'exam_submitted_date' => 'string', 'total_marks' => 'string', 'obtained_marks' => 'string', 'subject' => 'array'], $row);
        $this->assertSame(['2', '7'], [$row['obtained_marks'], $row['total_marks']]);
        $d = $this->ask('get-online-exam-result', ['online_exam_id' => $e->id]);
        $this->shape(['total_questions' => 'int', 'total_obtained_marks' => 'string', 'total_marks' => 'string'], $d);
        $this->assertSame([2, 3], [$d['correct_answers']['total_questions'], $d['in_correct_answers']['total_questions']]);
        $this->shape(['question_id' => 'int', 'marks' => 'int'], $d['correct_answers']['question_data'][0]);
    }

    public function test_late_answers_do_not_count(): void
    {
        $e = SchoolOnlineExam::where('title', 'Maths quiz')->first();
        $this->ask('get-online-exam-questions', ['exam_id' => $e->id, 'exam_key' => 1234]);
        $this->travel(17)->minutes();
        $this->send('student/submit-online-exam-answers', ['online_exam_id' => $e->id, 'answers_data' => []], true);
        $this->refused('get-online-exam-questions', ['exam_id' => $e->id, 'exam_key' => 1234], 105);
        $this->assertNull(SchoolAttempt::where('online_exam_id', $e->id)->first()->submitted_at);
        $this->assertNotContains('Maths quiz', array_column($this->ask('get-online-exam-list')['data'], 'title'));

        // Starting shortly before the end gives only what is left.
        $this->newcomer();
        $this->ask('get-profile-data');
        $this->travelTo($e->end_at->copy()->subMinutes(3));
        $this->assertEqualsWithDelta(180, $this->getJson("/api/school/student/get-online-exam-questions?exam_id={$e->id}&exam_key=1234")->json('seconds_left'), 2);
        $this->travelTo($e->end_at->copy()->addSecond());
        $this->newcomer('late@superapp.test');
        $this->ask('get-profile-data');
        $this->refused('get-online-exam-questions', ['exam_id' => $e->id, 'exam_key' => 1234]);
    }

    public function test_change_of_password(): void
    {
        $u = $this->newcomer();
        $token = $u->createToken('app')->plainTextToken;
        $this->app['auth']->forgetGuards();
        $go = fn ($old, $new, $again) => $this->withToken($token)->postJson('/api/school/change-password', ['current_password' => $old, 'new_password' => $new, 'new_confirm_password' => $again])->assertOk()->json();
        $this->assertSame(109, $go('wrong', 'new-pass-1', 'new-pass-1')['code']);
        $this->assertTrue($go('secret-pass', 'new-pass-1', 'other')['error']);
        $this->assertTrue($go('secret-pass', '123', '123')['error']);
        $this->assertFalse($go('secret-pass', 'new-pass-1', 'new-pass-1')['error']);
        $this->assertTrue(Hash::check('new-pass-1', $u->fresh()->password));
    }

    public function test_the_admin_panel_runs_the_school(): void
    {
        cache()->flush();
        $student = $this->s->user;
        $admin = User::where('role', 'admin')->first() ?? User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin']);
        $this->actingAs($admin->fresh(), 'web');
        $class = $this->s->class_id;

        // Marks for a paper, and an empty field takes a mark away.
        $exam = SchoolExam::where('name', 'Second term exam')->first();
        $paper = $exam->papers->first();
        $enter = fn ($marks) => Livewire::test(ManageSchoolExams::class)->mountAction(TestAction::make('marks')->table($exam))->setActionData(['paper' => $paper->id])->setActionData(['marks' => [$this->s->id => $marks]])->callMountedAction();
        $enter(120)->assertHasActionErrors();
        $enter(88)->assertHasNoActionErrors();
        $this->assertSame(88, $paper->marks()->first()->marks);
        $enter(null)->assertHasNoActionErrors();
        $this->assertSame(0, $paper->marks()->count());

        $x = SchoolSubmission::where('status', 0)->first();
        Livewire::test(ManageSchoolSubmissions::class)->callAction(TestAction::make('mark')->table($x), ['status' => 1, 'points' => 99])->assertHasActionErrors();
        Livewire::test(ManageSchoolSubmissions::class)->callAction(TestAction::make('mark')->table($x), ['status' => 1, 'points' => 12, 'feedback' => 'Good'])->assertHasNoActionErrors();
        $this->assertSame([1, 12, 'Good'], [$x->fresh()->status, $x->fresh()->points, $x->fresh()->feedback]);

        Livewire::test(ManageSchoolAttendances::class)->callAction('take', ['class_id' => $class, 'date' => today()->toDateString(), 'absent' => [$this->s->id]])->assertHasNoActionErrors();
        $this->assertFalse($this->s->attendances()->whereDate('date', today())->sole()->is_present);

        $maths = SchoolOnlineExam::first()->subject_id;
        $new = fn (bool $right) => ['class_id' => $class, 'subject_id' => $maths, 'title' => 'Panel quiz', 'exam_key' => 777, 'duration' => 5, 'start_at' => now()->subHour(), 'end_at' => now()->addHour(), 'is_active' => true,
            'questions' => [['question' => '1 + 1?', 'marks' => 2, 'options' => [['text' => '2', 'is_correct' => $right], ['text' => '3', 'is_correct' => false]]]]];
        Livewire::test(ManageSchoolOnlineExams::class)->callAction('create', $new(false))->assertHasActionErrors();
        Livewire::test(ManageSchoolOnlineExams::class)->callAction('create', $new(true))->assertHasNoActionErrors();

        // One open class at a time.
        $nine = SchoolClass::where('name', 'Class 9')->first();
        $nine->update(['is_open' => true]);
        $this->assertSame(1, SchoolClass::where('is_open', true)->count());

        // A link to a private file works for the admin, signed and for a short time.
        $this->assertStringContainsString('expiration=', Livewire::test(ManageSchoolSubmissions::class)->html());

        Sanctum::actingAs($student);
        $this->assertContains('Panel quiz', array_column($this->ask('get-online-exam-list')['data'], 'title'));
    }

    public function test_the_seeder_can_run_twice(): void
    {
        $this->seed(SchoolSeeder::class);
        $this->assertSame([2, 1], [SchoolClass::count(), SchoolStudent::count()]);
    }
}
