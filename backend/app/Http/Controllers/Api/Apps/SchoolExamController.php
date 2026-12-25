<?php

namespace App\Http\Controllers\Api\Apps;

use App\Models\SchoolAttempt;
use App\Models\SchoolExam;
use App\Models\SchoolExamPaper;
use App\Models\SchoolGrade;
use App\Models\SchoolOnlineExam;
use App\Models\SchoolQuestion;
use App\Models\SchoolStudent;
use App\Support\Present;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/** Exams at school with their marks, and online exams, which are timed and marked here. */
class SchoolExamController extends SchoolController
{
    /** Seconds a finished exam may still be on its way to us. */
    private const GRACE = 60;

    // ---------------------------------------------------------------- at school

    public function exams(Request $r)
    {
        $s = $this->student($r);
        $list = SchoolExam::with(['year', 'papers' => fn ($q) => $q->whereIn('subject_id', $s->subjectIds())])->where('class_id', $s->class_id)->get()
            ->filter(fn ($e) => $e->papers->isNotEmpty())->sortByDesc(fn ($e) => $e->papers->first()->date)->map(function ($e) {
                [$first, $last] = [$e->papers->first(), $e->papers->last()];
                $status = now()->lt($first->date->copy()->setTimeFromTimeString($first->start_time)) ? 0 : (now()->lte($last->date->copy()->setTimeFromTimeString($last->end_time)) ? 1 : 2);

                return ['id' => $e->id, 'name' => $e->name, 'description' => (string) $e->description, 'publish' => (int) $e->is_published, 'session_year' => (string) $e->year?->name,
                    'exam_starting_date' => $first->date->toDateString(), 'exam_ending_date' => $last->date->toDateString(), 'exam_status' => (string) $status];
            });
        // The filter counts from 1, because 0 means all.
        if ($wanted = $r->integer('status')) {
            $list = $list->where('exam_status', (string) ($wanted - 1));
        }

        return $this->answer($list->values());
    }

    public function examPapers(Request $r)
    {
        $s = $this->student($r);
        $e = SchoolExam::where('class_id', $s->class_id)->find($r->integer('exam_id')) ?? $this->refuse('This exam is not for your class');

        return $this->answer($e->papers()->with('subject')->whereIn('subject_id', $s->subjectIds())->get()->map(fn ($p) => [
            'id' => $p->id, 'total_marks' => $p->total_marks, 'passing_marks' => $p->passing_marks, 'date' => $p->date->toDateString(),
            'starting_time' => $p->start_time, 'ending_time' => $p->end_time, 'subject' => $this->subject($p->subject),
        ]));
    }

    /** Marks show once the school has published them. */
    public function marks(Request $r)
    {
        $s = $this->student($r);
        $mine = fn ($q) => $q->where('student_id', $s->id);
        $exams = SchoolExam::with(['year', 'papers' => fn ($q) => $q->whereHas('marks', $mine), 'papers.subject', 'papers.marks' => $mine])
            ->where('is_published', true)->whereHas('papers.marks', $mine)->withMax('papers', 'date')->orderByDesc('papers_max_date')->paginate(self::PER_PAGE);

        return $this->answer($exams->getCollection()->map(function ($e) {
            $total = (int) $e->papers->sum('total_marks');
            $got = (int) $e->papers->sum(fn ($p) => $p->marks->first()->marks);

            return [
                'result' => ['result_id' => $e->id, 'exam_id' => $e->id, 'exam_name' => $e->name, 'description' => (string) $e->description, 'exam_date' => $e->papers->first()->date->toDateString(),
                    'session_year' => (string) $e->year?->name, 'total_marks' => $total, 'obtained_marks' => $got, 'percentage' => $this->percentage($got, $total), 'grade' => SchoolGrade::for((float) $this->percentage($got, $total))],
                'exam_marks' => $e->papers->map(fn (SchoolExamPaper $p) => ['subject_name' => $p->subject->name, 'subject_type' => $p->subject->type, 'total_marks' => $p->total_marks,
                    'obtained_marks' => $p->marks->first()->marks, 'passing_marks' => $p->passing_marks, 'grade' => SchoolGrade::for((float) $this->percentage($p->marks->first()->marks, $p->total_marks))]),
            ];
        }), more: ['current_page' => $exams->currentPage(), 'last_page' => $exams->lastPage()]);
    }

    // ---------------------------------------------------------------- online

    /** Exams that can still be taken: not over, and not begun by this student unless the time is still running. */
    public function onlineExams(Request $r)
    {
        $s = $this->student($r);
        $q = $this->onlineExamsOf($s, $r)->with('subject')->withSum('questions', 'marks')->whereHas('questions')->where('end_at', '>', now())
            ->whereDoesntHave('attempts', fn ($q) => $q->where('student_id', $s->id)->where(fn ($q) => $q->whereNotNull('submitted_at')
                ->orWhereRaw('date_add(started_at, interval school_online_exams.duration minute) < ?', [now()])));

        return $this->answer(Present::page($q->orderBy('start_at')->orderBy('id')->paginate(self::PER_PAGE), fn ($e) => [
            'exam_id' => $e->id, 'title' => $e->title, 'duration' => $e->duration, 'start_date' => (string) $e->start_at, 'end_date' => (string) $e->end_at,
            'total_marks' => (string) (int) $e->questions_sum_marks, 'subject' => $this->subject($e->subject),
            // The teacher tells the class the key; it is compared here and never sent.
            'exam_key' => 0,
        ]));
    }

    /** Opening the questions starts the clock. */
    public function questions(Request $r)
    {
        $s = $this->student($r);
        $e = $this->onlineExamsOf($s, $r)->with('questions.options')->find($r->integer('exam_id')) ?? $this->refuse('This exam is not for your class');
        if (now()->lt($e->start_at)) {
            $this->refuse('This exam has not started yet', 106);
        }
        $old = $e->attempts()->where('student_id', $s->id)->first();
        if ($old && ($old->submitted_at || now()->gt($this->endsAt($e, $old)))) {
            $this->refuse('You have already taken this exam', 105);
        }
        if (now()->gte($e->end_at)) {
            $this->refuse('This exam is over');
        }
        if ($e->exam_key !== $r->integer('exam_key')) {
            $this->refuse('This exam key is not right');
        }
        if ($e->questions->isEmpty()) {
            $this->refuse('This exam has no questions yet');
        }
        $a = $old ?? SchoolAttempt::createOrFirst(['online_exam_id' => $e->id, 'student_id' => $s->id], ['started_at' => now()]);

        return $this->answer($e->questions->map(fn (SchoolQuestion $q) => [
            'id' => $q->id, 'question' => $q->question, 'question_type' => (int) $q->is_math, 'image' => $q->image ? Present::image($q->image) : '', 'note' => (string) $q->note, 'marks' => $q->marks,
            'options' => $q->options->map(fn ($o) => ['id' => $o->id, 'option' => $o->text]),
            // The app only counts these, to say how many options to choose. Which ones is never sent.
            'answers' => array_fill(0, $q->options->where('is_correct', true)->count(), ['id' => 0, 'option_id' => 0, 'answer' => '']),
        ]), more: [
            'total_marks' => (int) $e->questions->sum('marks'), 'total_questions' => $e->questions->count(),
            'seconds_left' => max(0, (int) now()->diffInSeconds($this->endsAt($e, $a))),
        ]);
    }

    public function submitAnswers(Request $r)
    {
        $s = $this->student($r);
        $d = $this->valid($r, ['online_exam_id' => 'required|integer', 'answers_data' => 'present|array|max:500', 'answers_data.*.question_id' => 'required|integer|distinct', 'answers_data.*.option_id' => 'present|array|max:50', 'answers_data.*.option_id.*' => 'integer']);
        $e = SchoolOnlineExam::with('questions.options')->where('class_id', $s->class_id)->find($d['online_exam_id']) ?? $this->refuse('This exam is not for your class');
        DB::transaction(function () use ($s, $e, $d) {
            $a = $e->attempts()->where('student_id', $s->id)->lockForUpdate()->first() ?? $this->refuse('You have not started this exam');
            if ($a->submitted_at) {
                $this->refuse('You have already taken this exam', 105);
            }
            if (now()->gt($this->endsAt($e, $a)->addSeconds(self::GRACE))) {
                $this->refuse('The time for this exam is over, so your answers could not be counted');
            }
            $given = collect($d['answers_data'])->mapWithKeys(fn ($x) => [(int) $x['question_id'] => array_map('intval', $x['option_id'])]);
            $answers = $e->questions->mapWithKeys(function (SchoolQuestion $q) use ($given) {
                $chosen = $q->options->pluck('id')->intersect($given->get($q->id, []))->sort()->values()->all();
                $right = $q->options->where('is_correct', true)->pluck('id')->sort()->values()->all();

                return [$q->id => ['options' => $chosen, 'right' => $right !== [] && $chosen === $right, 'marks' => $q->marks]];
            });
            $a->update(['submitted_at' => now(), 'answers' => $answers->all(), 'total_marks' => $answers->sum('marks'), 'marks' => $answers->where('right', true)->sum('marks')]);
        });

        return $this->answer(null, 'Your answers are handed in');
    }

    /** Results wait until the exam is over for everybody, so nobody can pass them on. */
    public function results(Request $r)
    {
        $s = $this->student($r);
        $q = $this->taken($s, $r)->with('onlineExam.subject')->latest('submitted_at')->latest('id');

        return $this->answer(Present::page($q->paginate(self::PER_PAGE), fn ($a) => [
            'online_exam_id' => $a->online_exam_id, 'title' => $a->onlineExam->title, 'exam_submitted_date' => (string) $a->submitted_at,
            'total_marks' => (string) $a->total_marks, 'obtained_marks' => (string) $a->marks, 'subject' => $this->subject($a->onlineExam->subject),
        ]));
    }

    public function result(Request $r)
    {
        $s = $this->student($r);
        $a = $s->attempts()->with('onlineExam')->where('online_exam_id', $r->integer('online_exam_id'))->whereNotNull('submitted_at')->first() ?? $this->refuse('You have not taken this exam');
        if (now()->lt($a->onlineExam->end_at)) {
            $this->refuse('The result comes when the exam is over for everybody: '.$a->onlineExam->end_at->format('d M Y, h:i A'));
        }
        [$right, $wrong] = collect($a->answers)->map(fn ($x, $id) => ['question_id' => (int) $id, 'marks' => $x['marks'], 'right' => $x['right']])->values()->partition('right');
        $list = fn ($c) => ['total_questions' => $c->count(), 'question_data' => $c->map(fn ($x) => ['question_id' => $x['question_id'], 'marks' => $x['marks']])->values()];

        return $this->answer(['total_questions' => count($a->answers ?? []), 'correct_answers' => $list($right), 'in_correct_answers' => $list($wrong),
            'total_obtained_marks' => (string) $a->marks, 'total_marks' => (string) $a->total_marks]);
    }

    public function report(Request $r)
    {
        $s = $this->student($r);
        // Exams from before the student came do not count as missed.
        $over = $this->onlineExamsOf($s, $r)->whereHas('questions')->where('end_at', '<=', now())
            ->where(fn ($q) => $q->where('end_at', '>=', $s->created_at)->orWhereHas('attempts', fn ($q) => $q->where('student_id', $s->id)))->count();
        if (! $over) {
            return $this->answer([]);
        }
        $q = $this->taken($s, $r);
        [$n, $got, $of] = [(clone $q)->count(), (int) (clone $q)->sum('marks'), (int) (clone $q)->sum('total_marks')];

        return $this->answer([
            'attempted' => $n, 'missed_exams' => $over - $n, 'total_exams' => $over,
            'percentage' => $this->percentage($got, $of), 'total_obtained_marks' => (string) $got, 'total_marks' => (string) $of,
            'exam_list' => Present::page($q->with('onlineExam')->latest('submitted_at')->latest('id')->paginate(self::PER_PAGE), fn ($a) => [
                'online_exam_id' => $a->online_exam_id, 'title' => $a->onlineExam->title, 'obtained_marks' => (string) $a->marks, 'total_marks' => (string) $a->total_marks,
            ]),
        ]);
    }

    // ---------------------------------------------------------------- helpers

    private function endsAt(SchoolOnlineExam $e, SchoolAttempt $a)
    {
        return $a->started_at->copy()->addMinutes($e->duration)->min($e->end_at)->copy();
    }

    private function onlineExamsOf(SchoolStudent $s, Request $r)
    {
        $subject = $this->subjectId($r, $s);

        return SchoolOnlineExam::where('is_active', true)->where('class_id', $s->class_id)->whereIn('subject_id', $subject ? [$subject] : $s->subjectIds());
    }

    private function taken(SchoolStudent $s, Request $r)
    {
        return SchoolAttempt::where('student_id', $s->id)->whereNotNull('submitted_at')->whereIn('online_exam_id', $this->onlineExamsOf($s, $r)->where('end_at', '<=', now())->select('id'));
    }
}
