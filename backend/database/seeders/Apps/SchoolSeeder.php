<?php

namespace Database\Seeders\Apps;

use App\Models;
use App\Models\SchoolAnnouncement;
use App\Models\SchoolAssignment;
use App\Models\SchoolClass;
use App\Models\SchoolExam;
use App\Models\SchoolGrade;
use App\Models\SchoolHoliday;
use App\Models\SchoolLesson;
use App\Models\SchoolOnlineExam;
use App\Models\SchoolSlider;
use App\Models\SchoolStudent;
use App\Models\SchoolSubject;
use App\Models\SchoolText;
use App\Models\SchoolYear;
use App\Models\User;
use Database\Seeders\Art;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

/** A small demo school. Dates count from today, so every screen has something to show. */
class SchoolSeeder extends Seeder
{
    private const CLIP = 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';

    private const FILM = 'https://www.youtube.com/watch?v=aqz-KE-bpKQ';

    private int $sheets = 0;

    public function run(): void
    {
        if (SchoolClass::exists()) {
            return;
        }
        DB::transaction(fn () => $this->school());
    }

    private function school(): void
    {
        foreach ([
            ['school_name', 'Name of the school', 'Sunrise School'], ['school_tagline', 'Line under the name', 'Learn something every day'],
            ['app_link', 'Android link for "share" and "rate" (empty hides both)', ''], ['ios_app_link', 'iPhone link for "share" and "rate" (empty hides both)', ''],
            ['online_exam_rules', 'Rules shown before an online exam', '<ul><li>You can take an exam only once.</li><li>The time starts when you enter the exam key and does not stop.</li><li>Your answers are handed in by themselves when the time is over.</li><li>Results come when the exam is over for everybody.</li></ul>'],
            ['about_us', 'About us', '<h3>Sunrise School</h3><p>We are a small school where every child is known by name. This is demo text: change it in the admin panel under School, Texts.</p>'],
            ['contact_us', 'Contact us', '<h3>Office</h3><p>Monday to Friday, 08:00 to 14:00</p><p>Email: office@school.test<br>Phone: +92 300 0000000</p>'],
            ['privacy_policy', 'Privacy policy', '<h3>Privacy</h3><p>Marks, attendance and handed-in work are seen only by the student and the school. Please replace this demo text with your own policy.</p>'],
            ['terms_condition', 'Terms and conditions', '<h3>Terms</h3><p>Please hand in your own work and treat other people with respect. Please replace this demo text with your own terms.</p>'],
        ] as [$key, $label, $value]) {
            SchoolText::firstOrCreate(['key' => $key], compact('label', 'value'));
        }
        foreach (['A+' => 90, 'A' => 80, 'B' => 70, 'C' => 60, 'D' => 50, 'E' => 40, 'F' => 0] as $name => $from) {
            SchoolGrade::create(compact('name', 'from'));
        }
        foreach (['year', 'exam'] as $i => $art) {
            SchoolSlider::create(['image' => $this->art("ban-{$art}"), 'sort' => $i]);
        }
        $start = today()->subMonths(5)->startOfMonth();
        $year = SchoolYear::create(['name' => $start->format('Y').' - '.$start->copy()->addYear()->format('Y'), 'start_date' => $start, 'end_date' => $start->copy()->addYear()->subDay(), 'is_current' => true]);
        foreach ([[-40, 'Sports Day', 'Games for all classes on the big field.'], [6, 'Winter Break', 'The school is closed.'], [7, 'Winter Break', 'The school is closed.'], [34, 'Teachers\' Training', 'No lessons today.'], [75, 'Spring Festival', 'Music, food and a small show.']] as [$days, $title, $text]) {
            SchoolHoliday::create(['date' => today()->addDays($days), 'title' => $title, 'description' => $text]);
        }

        // Everybody new lands here; the admin can open another class instead.
        $class = SchoolClass::create(['name' => 'Class 8', 'section' => 'A', 'medium' => 'English', 'shift' => 'Morning', 'shift_start' => '08:00', 'shift_end' => '13:00', 'is_open' => true]);
        SchoolClass::create(['name' => 'Class 9', 'section' => 'A', 'medium' => 'English', 'shift' => 'Morning', 'shift_start' => '08:00', 'shift_end' => '13:00']);
        $teachers = collect([['Sara', 'Malik'], ['Omar', 'Hadi'], ['Lena', 'Brook'], ['Bilal', 'Noor']])->map(fn ($n) => Models\SchoolTeacher::create(['first_name' => $n[0], 'last_name' => $n[1]]));
        $languages = $class->electiveGroups()->create(['name' => 'Choose one', 'selectable' => 1]);
        $given = [];
        foreach ([['Mathematics', 'MAT', '#3f7cc4', 'maths', 'Theory', 0], ['English', 'ENG', '#d8643f', 'english', 'Theory', 2], ['Physics', 'PHY', '#7a52b8', 'physics', 'Theory', 1], ['Chemistry', 'CHE', '#2f9e73', 'chemistry', 'Practical', 1], ['Computer', 'CS', '#37566b', 'computer', 'Practical', 3], ['History', 'HIS', '#a8772d', 'history', 'Theory', 2],
            ['Art', 'ART', '#c94277', 'art', 'Practical', 3], ['Music', 'MUS', '#1f8fa8', 'music', 'Practical', 3], ['Geography', 'GEO', '#5b8c3a', 'geography', 'Theory', 0]] as $i => [$name, $code, $color, $art, $type, $t]) {
            $s = SchoolSubject::create(compact('name', 'code', 'color', 'type') + ['image' => $this->art($art)]);
            $given[$name] = $class->classSubjects()->create(['subject_id' => $s->id, 'teacher_id' => $teachers[$t]->id, 'elective_group_id' => $i > 5 ? $languages->id : null]);
        }
        $id = fn (string $name) => $given[$name]->subject_id;

        $week = [['Mathematics', 'English', 'Physics', 'Computer', 'ART'], ['Chemistry', 'Mathematics', 'History', 'English', 'Physics'], ['English', 'Physics', 'Mathematics', 'ART', 'Computer'], ['History', 'Chemistry', 'English', 'Mathematics', 'Physics'], ['Mathematics', 'Computer', 'Chemistry', 'History', 'ART'], ['English', 'Mathematics', 'ART']];
        foreach ($week as $day => $names) {
            foreach ($names as $n => $name) {
                $slot = ['day' => $day + 1, 'start_time' => sprintf('%02d:00', 8 + $n), 'end_time' => sprintf('%02d:50', 8 + $n)];
                // The electives run at the same time.
                foreach ($name === 'ART' ? ['Art', 'Music', 'Geography'] : [$name] as $x) {
                    $class->slots()->create($slot + ['class_subject_id' => $given[$x]->id]);
                }
            }
        }

        foreach ([
            'Mathematics' => [['Fractions', 'Adding, comparing and simplifying parts of a whole.', ['Simplify fractions', 'Add and subtract']], ['Equations', 'Finding the unknown number.', ['One unknown', 'Word problems']]],
            'English' => [['Telling a story', 'How to describe what you see.', ['Watch and describe', 'Past tense']]],
            'Physics' => [['Motion', 'Speed, distance and time.', ['Speed', 'Reading a graph']]],
            'Chemistry' => [['Mixtures', 'What happens when things are mixed.', ['Solutions', 'Separating mixtures']]],
            'Computer' => [['First program', 'Steps, loops and choices.', ['What is a program?', 'Loops']]],
            'History' => [['Old cities', 'How people lived long ago.', ['Rivers and cities']]],
            'Art' => [['Colours', 'Mixing and using colours.', ['Warm and cold colours']]], 'Music' => [['Rhythm', 'Counting the beat.', ['Clap along']]], 'Geography' => [['Maps', 'Reading a map.', ['Signs on a map']]],
        ] as $subject => $lessons) {
            foreach ($lessons as $i => [$name, $text, $topics]) {
                $l = SchoolLesson::create(['class_id' => $class->id, 'subject_id' => $id($subject), 'name' => $name, 'description' => $text, 'sort' => $i]);
                $this->material($l, "{$name} worksheet");
                $l->files()->create(['type' => 3, 'name' => 'Short clip', 'url' => self::CLIP, 'thumbnail' => $this->art('ban-year')]);
                foreach ($topics as $n => $topic) {
                    $t = $l->topics()->create(['name' => $topic, 'description' => "Read, watch and practise: {$topic}.", 'sort' => $n]);
                    $this->material($t, $topic);
                    $t->files()->create($n ? ['type' => 3, 'name' => 'Short clip', 'url' => self::CLIP, 'thumbnail' => $this->art('ban-exam')] : ['type' => 2, 'name' => 'Short film', 'url' => self::FILM, 'thumbnail' => $this->art('ban-year')]);
                }
            }
        }

        foreach ([[null, null, 'Winter break', 'The school is closed next week. We wish you a good rest.', 0], [$class->id, null, 'Key for the maths quiz', 'The online maths quiz is open. Your exam key is 1234.', 1], [null, null, 'Library is open longer', 'From now on the library is open until 15:00.', 4], [$class->id, null, 'Class trip', 'We visit the museum next month. Please bring the signed form.', 9],
            [$class->id, 'Mathematics', 'Bring a ruler', 'We draw graphs in the next lesson.', 1], [$class->id, 'English', 'New book', 'We start a new story on Monday.', 2], [$class->id, 'Physics', 'Lab coats', 'The next lesson is in the lab.', 3]] as $i => [$c, $subject, $title, $text, $ago]) {
            $a = SchoolAnnouncement::create(['class_id' => $c, 'subject_id' => $subject ? $id($subject) : null, 'title' => $title, 'description' => $text]);
            $this->dated($a, now()->subDays($ago));
            $i === 3 && $this->material($a, 'Class trip form');
        }

        $work = [];
        foreach ([['Mathematics', 'Fractions worksheet', 7, 20, true], ['English', 'Write a short story', 4, 25, true], ['Physics', 'Measure your speed', 10, 15, false], ['Computer', 'Draw a flow chart', 2, 10, true], ['Chemistry', 'Lab report: solutions', -6, 30, false], ['History', 'A city by the river', -3, 20, true], ['Mathematics', 'Ten equations', -12, 20, false], ['English', 'Past tense exercise', -2, 10, true]] as [$subject, $name, $due, $points, $again]) {
            $work[$name] = SchoolAssignment::create(['class_id' => $class->id, 'subject_id' => $id($subject), 'name' => $name, 'instructions' => 'Please use the worksheet and hand in a PDF, a document or clear photos.', 'due_at' => today()->addDays($due)->setTime(18, 0), 'points' => $points, 'resubmission' => $again, 'extra_days' => $again ? 5 : 0]);
            $this->dated($work[$name], now()->addDays(min(-1, $due - 7)));
            $this->material($work[$name], $name);
        }

        $papers = [];
        foreach ([['First term exam', -60, true], ['Second term exam', 12, false], ['Weekly tests', -1, false]] as [$name, $from, $published]) {
            $e = SchoolExam::create(['class_id' => $class->id, 'year_id' => $year->id, 'name' => $name, 'description' => 'Please be in the room ten minutes early.', 'is_published' => $published]);
            foreach (['Mathematics', 'English', 'Physics', 'Chemistry', 'Computer', 'History'] as $i => $subject) {
                $papers[$name][$subject] = $e->papers()->create(['subject_id' => $id($subject), 'date' => today()->addDays($from + $i), 'start_time' => '09:00', 'end_time' => '11:00', 'total_marks' => 100, 'passing_marks' => 40]);
            }
        }

        $quiz = [];
        foreach ([['Maths quiz', 'Mathematics', 1234, -1, 21, 15], ['English quiz', 'English', 4321, 3, 5, 20], ['Physics quiz', 'Physics', 1111, -12, -10, 20], ['History quiz', 'History', 2222, -8, -7, 20], ['Maths warm-up', 'Mathematics', 3333, -25, -24, 10]] as [$title, $subject, $key, $from, $to, $minutes]) {
            $quiz[$title] = $x = SchoolOnlineExam::create(['class_id' => $class->id, 'subject_id' => $id($subject), 'title' => $title, 'exam_key' => $key, 'duration' => $minutes, 'start_at' => today()->addDays($from)->setTime(8, 0), 'end_at' => today()->addDays($to)->setTime(20, 0)]);
            foreach (self::QUESTIONS[$subject] as $i => [$q, $marks, $right, $wrong]) {
                $question = $x->questions()->create(['question' => $q, 'marks' => $marks, 'sort' => $i, 'note' => count($right) > 1 ? 'More than one answer is right.' : null]);
                foreach (collect($right)->map(fn ($t) => [$t, true])->merge(collect($wrong)->map(fn ($t) => [$t, false]))->sortBy(0) as [$text, $ok]) {
                    $question->options()->create(['text' => $text, 'is_correct' => $ok]);
                }
            }
        }

        if ($user = User::where('email', 'customer@superapp.test')->first()) {
            $this->student($user, $class, $given, $work, $papers, $quiz, $start);
        }
    }

    private function student(User $user, SchoolClass $class, array $given, array $work, array $papers, array $quiz, $start): void
    {
        $s = SchoolStudent::create(['user_id' => $user->id, 'class_id' => $class->id, 'admission_no' => 'DEMO-001', 'roll_number' => 1, 'first_name' => 'Demo', 'last_name' => 'Customer', 'image' => $this->art('person1', 'doc-'), 'dob' => today()->subYears(14)->subDays(100), 'mobile' => $user->phone,
            'current_address' => '12 Garden Road, Lahore', 'permanent_address' => '12 Garden Road, Lahore', 'category' => 'General', 'blood_group' => 'B+', 'height' => '158 cm', 'weight' => '47 kg', 'admission_date' => $start]);
        $this->dated($s, $start);
        $s->electives()->attach($given['Art']->id);
        foreach ([['mother', 'Amina', 'Engineer', 'doc-', 'person2'], ['father', 'Kamran', 'Teacher', 'con-', 'person1'], ['guardian', 'Nadia', 'Doctor', 'con-', 'person2']] as [$relation, $name, $job, $pre, $art]) {
            $s->guardians()->create(['relation' => $relation, 'first_name' => $name, 'last_name' => 'Customer', 'occupation' => $job, 'email' => "{$relation}@school.test", 'mobile' => '+923000000000', 'image' => $this->art($art, $pre), 'dob' => today()->subYears(40), 'current_address' => '12 Garden Road, Lahore', 'permanent_address' => '12 Garden Road, Lahore']);
        }
        for ($d = today()->subDays(75), $n = 0; $d->lte(today()); $d->addDay()) {
            if (! $d->isSunday()) {
                $away = ++$n % 13 === 0;
                $s->attendances()->create(['date' => $d->toDateString(), 'is_present' => ! $away, 'remark' => $away ? 'Ill' : null]);
            }
        }
        foreach ([['Lab report: solutions', 1, 26, 'Clean and complete. Well done!'], ['Ten equations', 1, 17, 'Look at number 7 again.'], ['Past tense exercise', 2, 0, 'Some pages are missing. Please hand it in again.'], ['Measure your speed', 0, 0, null]] as [$name, $status, $points, $feedback]) {
            $x = $work[$name]->submissions()->create(['student_id' => $s->id, 'status' => $status, 'points' => $points, 'feedback' => $feedback]);
            $this->material($x, 'My work');
        }
        foreach (['Mathematics' => 91, 'English' => 78, 'Physics' => 84, 'Chemistry' => 66, 'Computer' => 95, 'History' => 38] as $subject => $marks) {
            $papers['First term exam'][$subject]->marks()->create(['student_id' => $s->id, 'marks' => $marks]);
        }
        foreach (['Physics quiz', 'Maths warm-up'] as $title) {
            $answers = $quiz[$title]->questions->values()->mapWithKeys(fn ($q, $i) => [$q->id => ['options' => $q->options->where('is_correct', $i !== 1)->take($i === 1 ? 1 : 9)->pluck('id')->values()->all(), 'right' => $i !== 1, 'marks' => $q->marks]]);
            $at = $quiz[$title]->start_at->copy()->addHours(2);
            $quiz[$title]->attempts()->create(['student_id' => $s->id, 'started_at' => $at, 'submitted_at' => $at->copy()->addMinutes(8), 'answers' => $answers->all(), 'total_marks' => $answers->sum('marks'), 'marks' => $answers->where('right', true)->sum('marks')]);
        }
    }

    private const QUESTIONS = [
        'Mathematics' => [['What is 3/4 + 1/4?', 1, ['1'], ['4/8', '3/16', '2']], ['Which numbers are even?', 2, ['12', '48'], ['7', '15']], ['x + 5 = 12. What is x?', 1, ['7'], ['5', '17', '12']], ['How many sides does a hexagon have?', 1, ['6'], ['5', '7', '8']], ['What is 15 % of 200?', 2, ['30'], ['15', '20', '35']]],
        'English' => [['What is the past tense of "go"?', 1, ['went'], ['goed', 'gone', 'going']], ['Which words are nouns?', 2, ['river', 'teacher'], ['quickly', 'blue']], ['Choose the right sentence.', 1, ['She has two cats.'], ['She have two cats.', 'She having two cats.']]],
        'Physics' => [['What does a thermometer measure?', 1, ['Temperature'], ['Speed', 'Weight', 'Time']], ['A car drives 100 km in 2 hours. How fast is it?', 2, ['50 km/h'], ['100 km/h', '200 km/h', '25 km/h']], ['Which of these give light?', 2, ['The sun', 'A candle'], ['The moon itself', 'A mirror itself']], ['What pulls things to the ground?', 1, ['Gravity'], ['Friction', 'Sound']]],
        'History' => [['Where were many of the first cities built?', 1, ['By rivers'], ['On ice', 'In deserts']], ['What did people write on before paper?', 1, ['Clay'], ['Plastic', 'Glass']]],
    ];

    private function dated(Model $m, $at): void
    {
        $m->forceFill(['created_at' => $at, 'updated_at' => $at])->saveQuietly();
    }

    /** Every entry gets a copy of its own, because a file goes when its entry goes. */
    private function material(Model $owner, string $name): void
    {
        $path = 'school/demo/sheet-'.(++$this->sheets).'.pdf';
        Storage::disk('local')->put($path, file_get_contents(database_path('seeders/art/sch-sheet.pdf')));
        $owner->files()->create(['type' => 1, 'name' => str_replace([':', '?'], '', $name), 'path' => $path]);
    }

    private function art(string $name, string $prefix = 'sch-'): string
    {
        $path = 'school/demo/'.Art::name("{$prefix}{$name}");
        Storage::disk('public')->exists($path) || Storage::disk('public')->put($path, Art::read("{$prefix}{$name}"));

        return $path;
    }
}
