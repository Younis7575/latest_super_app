<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Api\ApiController;
use App\Models\SchoolAnnouncement;
use App\Models\SchoolAssignment;
use App\Models\SchoolAttendance;
use App\Models\SchoolClass;
use App\Models\SchoolClassSubject;
use App\Models\SchoolElectiveGroup;
use App\Models\SchoolFile;
use App\Models\SchoolHoliday;
use App\Models\SchoolLesson;
use App\Models\SchoolSlider;
use App\Models\SchoolSlot;
use App\Models\SchoolStudent;
use App\Models\SchoolSubject;
use App\Models\SchoolSubmission;
use App\Models\SchoolText;
use App\Models\SchoolTopic;
use App\Models\SchoolYear;
use App\Models\User;
use App\Support\Present;
use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;

/**
 * E-School. Every answer is {error, message, data}; a refusal is a 200 with error = true,
 * the code the app knows (or 0) and a message for people.
 */
class SchoolController extends ApiController
{
    protected const NOT_ENROLLED = 110;

    /** What a student may hand in, and how big one file may be (KB). */
    private const UPLOADS = 'pdf,doc,docx,xls,xlsx,ppt,pptx,txt,jpg,jpeg,png,webp';

    private const UPLOAD_KB = 10240;

    // ---------------------------------------------------------------- everybody

    public function sliders()
    {
        return $this->answer(SchoolSlider::where('is_active', true)->orderBy('sort')->orderBy('id')->get()
            ->map(fn ($s) => ['id' => $s->id, 'image' => Present::image($s->image)]));
    }

    public function holidays()
    {
        return $this->answer(SchoolHoliday::orderBy('date')->get()->map(fn ($h) => [
            'id' => $h->id, 'date' => $h->date->toDateString(), 'title' => $h->title, 'description' => (string) $h->description,
            'created_at' => (string) $h->created_at, 'updated_at' => (string) $h->updated_at,
        ]));
    }

    public function settings(Request $r)
    {
        $type = $r->query('type');
        if (in_array($type, ['about_us', 'contact_us', 'privacy_policy', 'terms_condition'])) {
            return $this->answer($this->html($type));
        }
        if ($type !== 'app_settings') {
            $this->refuse('Unknown page');
        }
        $t = SchoolText::pluck('value', 'key');

        return $this->answer([
            'app_link' => (string) $t->get('app_link'), 'ios_app_link' => (string) $t->get('ios_app_link'),
            // The super app updates itself; the school never asks for it.
            'app_version' => '', 'ios_app_version' => '', 'force_app_update' => '0', 'app_maintenance' => '0',
            'school_name' => (string) $t->get('school_name'), 'school_tagline' => (string) $t->get('school_tagline'),
            'session_year' => $this->year(), 'fees_settings' => (object) [], 'online_payment' => '0',
            'online_exam_terms_condition' => $this->html('online_exam_rules'),
        ]);
    }

    // ---------------------------------------------------------------- the student

    /** The first call of the app. Somebody new gets a place in the class that is open for new students. */
    public function profile(Request $r)
    {
        $s = SchoolStudent::firstWhere('user_id', $r->user()->id) ?? $this->enrol($r->user());

        return $this->answer($this->presentStudent($this->checked($s)));
    }

    public function parents(Request $r)
    {
        $g = $this->student($r)->guardians->keyBy('relation');

        return $this->answer(collect(['mother', 'father', 'guardian'])->mapWithKeys(fn ($k) => [$k => [
            'id' => $g[$k]->id ?? 0, 'user_id' => 0, 'status' => 1,
            'gender' => ['mother' => 'Female', 'father' => 'Male', 'guardian' => ''][$k],
            'first_name' => $g[$k]->first_name ?? '', 'last_name' => $g[$k]->last_name ?? '',
            'email' => $g[$k]->email ?? '', 'mobile' => $g[$k]->mobile ?? '', 'occupation' => $g[$k]->occupation ?? '',
            'image' => Present::image($g[$k]->image ?? null), 'dob' => (string) ($g->get($k)?->dob?->toDateString()),
            'current_address' => $g[$k]->current_address ?? '', 'permanent_address' => $g[$k]->permanent_address ?? '',
        ]])->all());
    }

    public function changePassword(Request $r)
    {
        $d = $this->valid($r, ['current_password' => 'required|string', 'new_password' => 'required|string|min:6|max:200', 'new_confirm_password' => 'required|same:new_password'],
            ['new_confirm_password.same' => 'The two new passwords are not the same']);
        $u = $r->user();
        if (! Hash::check($d['current_password'], $u->password)) {
            $this->refuse('Current password is incorrect', 109);
        }
        $u->update(['password' => $d['new_password']]);
        $u->tokens()->whereKeyNot($u->currentAccessToken()->getKey())->delete();

        return $this->answer(null, 'Password changed');
    }

    // ---------------------------------------------------------------- subjects

    public function subjects(Request $r)
    {
        $s = $this->student($r);
        $core = SchoolClassSubject::with('subject')->where('class_id', $s->class_id)->whereNull('elective_group_id')->orderBy('id')->get();
        $data = ['core_subject' => $core->map(fn ($c) => ['class_id' => $c->class_id, 'subject' => $this->subject($c->subject)])];
        // Left out when the class has nothing to choose; an empty list sends the student to choose.
        if ($this->groups($s)->isNotEmpty()) {
            $data['elective_subject'] = $s->electives()->with('subject')->where('class_id', $s->class_id)->get()
                ->map(fn ($c) => ['subject' => $this->subject($c->subject)]);
        }

        return $this->answer($data);
    }

    public function classSubjects(Request $r)
    {
        return $this->answer(['elective_subject_group' => $this->groups($this->student($r))->map(fn ($g) => [
            'id' => $g->id, 'total_selectable_subjects' => min($g->selectable, $g->classSubjects->count()), 'total_subjects' => $g->classSubjects->count(),
            'elective_subjects' => $g->classSubjects->map(fn ($c) => ['subject' => $this->subject($c->subject)]),
        ])]);
    }

    public function selectSubjects(Request $r)
    {
        $s = $this->student($r);
        $d = $this->valid($r, ['subject_group' => 'required|array|max:50', 'subject_group.*.id' => 'required|integer|distinct', 'subject_group.*.subject_id' => 'required|array|max:50', 'subject_group.*.subject_id.*' => 'integer|distinct']);
        $wanted = collect($d['subject_group'])->mapWithKeys(fn ($g) => [(int) $g['id'] => array_map('intval', $g['subject_id'])]);
        $ids = [];
        foreach ($this->groups($s) as $g) {
            $chosen = $g->classSubjects->whereIn('subject_id', $wanted->get($g->id, []));
            $count = min($g->selectable, $g->classSubjects->count());
            if ($chosen->count() !== $count || count($wanted->get($g->id, [])) !== $count) {
                $this->refuse("Please choose {$count} of the subjects in \"{$g->name}\"");
            }
            array_push($ids, ...$chosen->modelKeys());
        }
        if (! $ids || $wanted->count() !== $this->groups($s)->count()) {
            $this->refuse('These subjects are not for your class');
        }
        DB::transaction(function () use ($s, $ids) {
            SchoolStudent::whereKey($s->id)->lockForUpdate()->first();
            if ($s->electives()->where('class_id', $s->class_id)->exists()) {
                $this->refuse('You have already chosen your subjects. Please ask the school to change them');
            }
            $s->electives()->sync($ids);
        });

        return $this->answer(null, 'Your subjects are saved');
    }

    public function timetable(Request $r)
    {
        $s = $this->student($r);

        return $this->answer(SchoolSlot::with(['classSubject.subject', 'classSubject.teacher'])->where('class_id', $s->class_id)->whereIn('class_subject_id', array_keys($s->classSubjectIds()))
            ->orderBy('day')->orderBy('start_time')->get()->map(fn ($t) => [
                'start_time' => $t->start_time, 'end_time' => $t->end_time, 'day' => $t->day, 'day_name' => SchoolSlot::DAYS[$t->day] ?? '',
                'subject' => $this->subject($t->classSubject->subject),
                'teacher_first_name' => (string) $t->classSubject->teacher?->first_name, 'teacher_last_name' => (string) $t->classSubject->teacher?->last_name,
            ]));
    }

    public function lessons(Request $r)
    {
        $s = $this->student($r);
        $subject = $this->subjectId($r, $s) ?: $this->refuse('Please choose a subject');

        return $this->answer(SchoolLesson::with(['files', 'topics.files'])->where('class_id', $s->class_id)->where('subject_id', $subject)->orderBy('sort')->orderBy('id')->get()->map(fn ($l) => [
            'id' => $l->id, 'name' => $l->name, 'description' => (string) $l->description, 'class_section_id' => $l->class_id, 'subject_id' => $l->subject_id,
            'file' => $this->files($l->files),
            'topic' => $l->topics->map(fn ($t) => $this->topic($t)),
        ]));
    }

    public function topics(Request $r)
    {
        $s = $this->student($r);
        $t = SchoolTopic::with(['files', 'lesson'])->where('lesson_id', $r->integer('lesson_id'))->find($r->integer('topic_id'));
        if (! $t || $t->lesson->class_id !== $s->class_id || ! in_array($t->lesson->subject_id, $s->subjectIds())) {
            $this->refuse('This topic is not for your class');
        }

        return $this->answer([$this->topic($t)]);
    }

    public function attendance(Request $r)
    {
        $s = $this->student($r);
        $d = $this->valid($r, ['month' => 'required|integer|between:1,12', 'year' => 'required|integer|between:2000,2100']);
        $year = $this->year();

        return $this->answer(['attendance' => $s->attendances()->whereYear('date', $d['year'])->whereMonth('date', $d['month'])->orderBy('date')->get()->map(fn (SchoolAttendance $a) => [
            'id' => $a->id, 'student_id' => $s->id, 'session_year_id' => $year->id ?? 0, 'type' => (int) $a->is_present, 'date' => $a->date->toDateString(), 'remark' => (string) $a->remark,
        ]), 'session_year' => $year]);
    }

    public function announcements(Request $r)
    {
        $s = $this->student($r);
        $q = SchoolAnnouncement::with('files')->where('is_active', true)->where(fn ($q) => $q->whereNull('class_id')->orWhere('class_id', $s->class_id));
        if ($r->query('type') === 'subject') {
            $q->where('subject_id', $this->subjectId($r, $s) ?: $this->refuse('Please choose a subject'));
        } else {
            $q->whereNull('subject_id');
        }

        return $this->answer(Present::page($q->latest()->latest('id')->paginate(self::PER_PAGE), fn ($a) => [
            'id' => $a->id, 'title' => $a->title, 'description' => (string) $a->description, 'created_at' => (string) $a->created_at, 'file' => $this->files($a->files),
        ]));
    }

    // ---------------------------------------------------------------- assignments

    public function assignments(Request $r)
    {
        $s = $this->student($r);
        $mine = fn ($q) => $q->where('student_id', $s->id);
        $q = $this->assignmentsOf($s, $r)->with(['files', 'subject', 'submissions' => $mine, 'submissions.files']);
        if ($id = $r->integer('assignment_id')) {
            $q->whereKey($id);
        }
        if ($r->filled('is_submitted')) {
            $r->boolean('is_submitted') ? $q->whereHas('submissions', $mine) : $q->whereDoesntHave('submissions', $mine);
        }

        return $this->answer(Present::page($q->latest()->latest('id')->paginate(self::PER_PAGE), fn ($a) => [
            'id' => $a->id, 'class_section_id' => $a->class_id, 'subject_id' => $a->subject_id, 'name' => $a->name, 'instructions' => (string) $a->instructions,
            'due_date' => (string) $a->due_at, 'points' => $a->points, 'resubmission' => (int) $a->resubmission, 'extra_days_for_resubmission' => $a->extra_days,
            'session_year_id' => 0, 'file' => $this->files($a->files), 'subject' => $this->subject($a->subject), 'created_at' => (string) $a->created_at,
            'submission' => ($x = $a->submissions->first()) ? $this->submission($x) : null,
        ]));
    }

    public function submitAssignment(Request $r)
    {
        $s = $this->student($r);
        $d = $this->valid($r, ['assignment_id' => 'required|integer', 'files' => 'required|array|min:1|max:10', 'files.*' => 'required|file|mimes:'.self::UPLOADS.'|extensions:'.self::UPLOADS.'|max:'.self::UPLOAD_KB], [
            'files.required' => 'Please add a file', 'files.max' => 'Please send no more than 10 files',
            'files.*.mimes' => 'Please send documents or pictures only', 'files.*.extensions' => 'Please send documents or pictures only',
            'files.*.max' => 'A file can be 10 MB at most', 'files.*.uploaded' => 'This file is too big',
        ]);
        $a = $this->assignmentsOf($s, $r)->find($d['assignment_id']) ?? $this->refuse('This assignment is not for your class');
        $paths = [];
        try {
            $x = DB::transaction(function () use ($r, $s, $a, &$paths) {
                // One at a time per student, so two quick taps cannot hand in twice.
                SchoolStudent::whereKey($s->id)->lockForUpdate()->first();
                $x = $a->submissions()->where('student_id', $s->id)->first();
                if ($x) {
                    if ($x->status !== SchoolSubmission::REJECTED || ! $a->resubmission) {
                        $this->refuse('You have already handed in this assignment', 104);
                    }
                    $this->inTime($a->due_at->copy()->addDays($a->extra_days));
                    $x->files->each->delete();
                    $x->update(['status' => SchoolSubmission::AGAIN, 'points' => 0]);
                } else {
                    $this->inTime($a->due_at);
                    $x = $a->submissions()->create(['student_id' => $s->id, 'status' => SchoolSubmission::IN_REVIEW]);
                }
                foreach ($r->file('files') as $f) {
                    $paths[] = $path = $f->store("school/submissions/{$x->id}", 'local');
                    $name = pathinfo($f->getClientOriginalName(), PATHINFO_FILENAME);
                    $x->files()->create(['type' => 1, 'name' => mb_substr(trim(preg_replace('/[^\pL\pN ._-]+/u', '_', $name)) ?: 'file', 0, 150), 'path' => $path]);
                }

                return $x;
            });
        } catch (\Throwable $e) {
            Storage::disk('local')->delete($paths);
            throw $e;
        }

        return $this->answer([$this->submission($x->fresh('files'))], 'Your work is handed in');
    }

    /** Undo works until the teacher has looked at it, and as long as it can be handed in again. */
    public function deleteSubmission(Request $r)
    {
        $s = $this->student($r);
        DB::transaction(function () use ($r, $s) {
            $x = $s->submissions()->with('assignment')->lockForUpdate()->find($r->integer('assignment_submission_id')) ?? $this->refuse('There is nothing to undo');
            $again = $x->status === SchoolSubmission::AGAIN;
            if (! $again && $x->status !== SchoolSubmission::IN_REVIEW) {
                $this->refuse('Your teacher has already looked at this work');
            }
            $this->inTime($again ? $x->assignment->due_at->copy()->addDays($x->assignment->extra_days) : $x->assignment->due_at);
            if ($again) {
                // It stays rejected, so it can still be handed in during the extra days.
                $x->files->each->delete();
                $x->update(['status' => SchoolSubmission::REJECTED]);
            } else {
                $x->delete();
            }
        });

        return $this->answer(null, 'Taken back');
    }

    public function assignmentReport(Request $r)
    {
        $s = $this->student($r);
        $q = $this->assignmentsOf($s, $r);
        $total = (clone $q)->count();
        $handedIn = (clone $q)->whereHas('submissions', fn ($q) => $q->where('student_id', $s->id))->count();
        $marked = (clone $q)->whereHas('submissions', fn ($q) => $q->where('student_id', $s->id)->where('status', SchoolSubmission::ACCEPTED));
        $points = (int) (clone $marked)->sum('points');
        $got = (int) SchoolSubmission::where('student_id', $s->id)->whereIn('assignment_id', (clone $marked)->select('id'))->sum('points');

        return $this->answer([
            'submitted_assignment_with_points_data' => Present::page($marked->with(['submissions' => fn ($q) => $q->where('student_id', $s->id)])->latest()->latest('id')->paginate(self::PER_PAGE), fn ($a) => [
                'assignment_id' => $a->id, 'assignment_name' => $a->name, 'obtained_points' => $a->submissions->first()->points, 'total_points' => $a->points,
            ]),
            'assignments' => $total, 'submitted_assignments' => $handedIn, 'unsubmitted_assignments' => $total - $handedIn,
            'percentage' => $this->percentage($got, $points), 'total_obtained_points' => (string) $got, 'total_points' => (string) $points,
        ]);
    }

    /** Files of a class are for that class only, and handed-in work for the student alone. */
    public function file(Request $r, SchoolFile $file)
    {
        abort_unless($file->path && $file->visibleTo($this->student($r)), 404, 'File not found');
        $disk = Storage::disk($file->disk());
        abort_unless($disk->exists($file->path), 404, 'File not found');

        return $disk->download($file->path, $file->name.'.'.pathinfo($file->path, PATHINFO_EXTENSION), ['Cache-Control' => 'private, no-store', 'X-Content-Type-Options' => 'nosniff']);
    }

    // ---------------------------------------------------------------- helpers

    protected function answer(mixed $data, string $message = 'OK', array $more = [])
    {
        return response()->json(['error' => false, 'message' => $message, 'code' => 200, 'data' => $data] + $more);
    }

    protected function refuse(string $message, int $code = 0): never
    {
        throw new HttpResponseException(response()->json(['error' => true, 'message' => $message, 'code' => $code, 'data' => null]));
    }

    protected function valid(Request $r, array $rules, array $messages = []): array
    {
        $v = Validator::make($r->all(), $rules, $messages);

        return $v->fails() ? $this->refuse($v->errors()->first()) : $v->validated();
    }

    protected function student(Request $r): SchoolStudent
    {
        return $this->checked(SchoolStudent::firstWhere('user_id', $r->user()->id));
    }

    private function checked(?SchoolStudent $s): SchoolStudent
    {
        if (! $s) {
            $this->refuse('You are not a student of this school yet. Please ask the school to add you.', self::NOT_ENROLLED);
        }
        if (! $s->is_active) {
            $this->refuse('Your place at this school is turned off. Please ask the school.', self::NOT_ENROLLED);
        }

        return $s;
    }

    private function enrol(User $u): ?SchoolStudent
    {
        return DB::transaction(function () use ($u) {
            // The lock gives every new student a roll number of their own.
            $class = SchoolClass::where('is_open', true)->orderBy('id')->lockForUpdate()->first();
            if (! $class) {
                return null;
            }
            $names = preg_split('/\s+/', trim($u->name), 2);

            return SchoolStudent::createOrFirst(['user_id' => $u->id], [
                'class_id' => $class->id, 'first_name' => $names[0] ?: 'Student', 'last_name' => $names[1] ?? null, 'mobile' => $u->phone,
                'roll_number' => 1 + (int) $class->students()->max('roll_number'), 'admission_no' => sprintf('S%05d', $u->id), 'admission_date' => today(),
            ])->fresh();
        });
    }

    /** The asked subject if the student has it; 0 when none was asked for. */
    protected function subjectId(Request $r, SchoolStudent $s): int
    {
        $id = $r->integer('subject_id');
        if ($id && ! in_array($id, $s->subjectIds())) {
            $this->refuse('This subject is not one of yours');
        }

        return $id;
    }

    protected function subject(SchoolSubject $s): array
    {
        return ['id' => $s->id, 'name' => $s->name, 'code' => (string) $s->code, 'type' => $s->type, 'image' => Present::image($s->image), 'medium_id' => 0,
            'bg_color' => preg_match('/^#[0-9a-f]{6}$/i', $s->color) ? $s->color : '#3f7cc4'];
    }

    protected function percentage(int $got, int $of): string
    {
        return (string) ($of ? round($got / $of * 100, 2) : 0);
    }

    protected function year(): ?array
    {
        $y = SchoolYear::current();

        return $y ? ['id' => $y->id, 'name' => $y->name, 'default' => (int) $y->is_current, 'start_date' => $y->start_date->toDateString(), 'end_date' => $y->end_date->toDateString(), 'fee_due_charges' => '0', 'fee_due_date' => null] : null;
    }

    private function inTime(\DateTimeInterface $until): void
    {
        if (now()->gt($until)) {
            $this->refuse('The time for this assignment is over');
        }
    }

    private function assignmentsOf(SchoolStudent $s, Request $r)
    {
        $subject = $this->subjectId($r, $s);

        return SchoolAssignment::where('class_id', $s->class_id)->whereIn('subject_id', $subject ? [$subject] : $s->subjectIds());
    }

    private function groups(SchoolStudent $s): Collection
    {
        return SchoolElectiveGroup::with('classSubjects.subject')->where('class_id', $s->class_id)->where('selectable', '>', 0)->whereHas('classSubjects')->orderBy('id')->get();
    }

    private function html(string $key): string
    {
        return (string) str(SchoolText::get($key))->sanitizeHtml();
    }

    private function topic(SchoolTopic $t): array
    {
        return ['id' => $t->id, 'name' => $t->name, 'description' => (string) $t->description, 'lesson_id' => $t->lesson_id, 'file' => $this->files($t->files)];
    }

    private function submission(SchoolSubmission $x): array
    {
        return ['id' => $x->id, 'assignment_id' => $x->assignment_id, 'student_id' => $x->student_id, 'session_year_id' => 0, 'status' => $x->status, 'points' => $x->points,
            'feedback' => (string) $x->feedback, 'created_at' => (string) $x->created_at, 'updated_at' => (string) $x->updated_at, 'file' => $this->files($x->files)];
    }

    private function files(Collection $files): array
    {
        return $files->map(fn (SchoolFile $f) => [
            'id' => $f->id, 'type' => (string) $f->type, 'file_name' => $f->name, 'file_extension' => pathinfo((string) $f->path, PATHINFO_EXTENSION),
            'file_thumbnail' => $f->type === 1 ? '' : Present::image($f->thumbnail),
            'file_url' => match ($f->type) {
                2 => (string) $f->url,
                3 => $f->path ? Present::image($f->path) : (string) $f->url,
                default => url("api/school/files/{$f->id}"),
            },
        ])->values()->all();
    }

    private function presentStudent(SchoolStudent $s): array
    {
        $s->load(['user', 'schoolClass', 'guardians']);
        $c = $s->schoolClass;
        $guardian = $s->guardians->pluck('id', 'relation');

        return [
            'id' => $s->id, 'user_id' => $s->user_id, 'first_name' => $s->first_name, 'last_name' => (string) $s->last_name,
            'email' => (string) $s->user->email, 'mobile' => (string) ($s->mobile ?? $s->user->phone), 'image' => Present::image($s->image ?? $s->user->photo),
            'dob' => (string) $s->dob?->toDateString(), 'status' => 1, 'created_at' => (string) $s->created_at, 'updated_at' => (string) $s->updated_at,
            'current_address' => (string) $s->current_address, 'permanent_address' => (string) $s->permanent_address,
            'class_section_id' => $s->class_id, 'class_section_name' => $c->title, 'medium_name' => $c->medium, 'category_id' => 0, 'category_name' => (string) $s->category,
            'admission_no' => (string) $s->admission_no, 'roll_number' => $s->roll_number, 'admission_date' => (string) $s->admission_date?->toDateString(),
            'caste' => (string) $s->caste, 'religion' => (string) $s->religion, 'blood_group' => (string) $s->blood_group, 'height' => (string) $s->height, 'weight' => (string) $s->weight,
            'father_id' => $guardian['father'] ?? 0, 'mother_id' => $guardian['mother'] ?? 0, 'guardian_id' => $guardian['guardian'] ?? 0, 'is_new_admission' => 0,
            'shift' => $c->shift && $c->shift_start && $c->shift_end ? ['id' => $c->id, 'title' => $c->shift, 'start_time' => $c->shift_start, 'end_time' => $c->shift_end] : null,
        ];
    }
}
