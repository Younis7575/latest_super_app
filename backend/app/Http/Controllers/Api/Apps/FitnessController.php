<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Api\ApiController;
use App\Models\FitnessDayExercise;
use App\Models\FitnessDiet;
use App\Models\FitnessExercise;
use App\Models\FitnessNotice;
use App\Models\FitnessProduct;
use App\Models\FitnessTerm;
use App\Models\FitnessWorkout;
use App\Models\FitnessWorkoutDay;
use App\Support\Present;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class FitnessController extends ApiController
{
    /** Most list screens in the app never ask for page 2, so a page is generous. */
    private const PAGE_SIZE = 50;

    /** The picture has another name in every list. */
    private const PICTURE = [
        'body_part' => 'bodypart_image', 'equipment' => 'equipment_image', 'level' => 'level_image',
        'workout_type' => 'workouttype_image', 'diet_category' => 'categorydiet_image', 'product_category' => 'productcategory_image',
    ];

    public function home()
    {
        $terms = fn (string $kind) => $this->termQuery($kind)->limit(10)->get()->map(fn ($t) => $this->term($t));
        $workouts = $this->workoutQuery()->latest('id')->limit(10)->get();
        $mine = $this->favourites('fitness_workout', $workouts);

        return [
            'bodypart' => $terms('body_part'), 'equipment' => $terms('equipment'), 'level' => $terms('level'),
            'workout' => $workouts->map(fn ($w) => $this->presentWorkout($w, $mine)),
        ];
    }

    public function terms(string $kind)
    {
        return $this->list($this->termQuery($kind), fn ($t) => $this->term($t));
    }

    public function exercises(Request $r)
    {
        $q = FitnessExercise::with(['bodyParts', 'equipment', 'level'])->where('is_active', true)->latest('id');
        if ($ids = $this->ids($r, 'bodypart_id')) {
            $q->whereHas('bodyParts', fn ($b) => $b->whereIn('fitness_terms.id', $ids));
        }

        return $this->list($this->filter($q, $r, ['equipment_id' => 'equipment_id', 'level_ids' => 'level_id']), fn ($e) => $this->presentExercise($e));
    }

    public function exercise(Request $r)
    {
        return ['data' => $this->presentExercise(FitnessExercise::with(['bodyParts', 'equipment', 'level'])->where('is_active', true)->findOrFail((int) $r->query('id')))];
    }

    public function workouts(Request $r, bool $favourite = false)
    {
        $q = $this->filter($this->workoutQuery()->latest('id'), $r, ['workout_type_id' => 'workout_type_id', 'level_ids' => 'level_id']);
        if ($favourite) {
            $q->whereHas('favouritedBy', fn ($u) => $u->whereKey($r->user()->id));
        }

        return $this->list($q, fn ($w, $mine) => $this->presentWorkout($w, $mine), 'fitness_workout');
    }

    public function workout(Request $r)
    {
        $w = $this->workoutQuery()->with('days')->findOrFail((int) $r->query('id'));

        return [
            'data' => $this->presentWorkout($w, $this->favourites('fitness_workout', collect([$w]))),
            'workoutday' => $w->days->map(fn ($d) => ['id' => $d->id, 'workout_id' => $w->id, 'sequence' => $d->sequence, 'is_rest' => (int) $d->is_rest] + $this->dates($d)),
        ];
    }

    /** Exercises of one day of a workout. */
    public function day(Request $r)
    {
        $day = FitnessWorkoutDay::whereHas('workout', fn ($w) => $w->where('is_active', true))->findOrFail((int) $r->query('workout_day_id'));
        $q = FitnessDayExercise::with(['exercise.bodyParts', 'exercise.equipment', 'exercise.level'])->where('fitness_workout_day_id', $day->id)
            ->when($day->is_rest, fn ($q) => $q->whereRaw('1 = 0'))
            ->whereHas('exercise', fn ($e) => $e->where('is_active', true))->orderBy('sequence')->orderBy('id');

        return $this->list($q, fn ($x) => [
            'id' => $x->id, 'workout_id' => $day->fitness_workout_id, 'workout_day_id' => $day->id, 'exercise_id' => $x->fitness_exercise_id,
            'exercise_image' => Present::image($x->exercise->image), 'exercise_title' => $x->exercise->title, 'exercise_is_premium' => (int) $x->exercise->is_premium,
            'exercise' => $this->presentExercise($x->exercise), 'sequence' => $x->sequence,
        ] + $this->dates($x));
    }

    public function diets(Request $r, bool $favourite = false)
    {
        $q = $this->filter(FitnessDiet::with('category')->where('is_active', true)->latest('id'), $r, ['categorydiet_id' => 'category_id']);
        if ($favourite) {
            $q->whereHas('favouritedBy', fn ($u) => $u->whereKey($r->user()->id));
        } elseif (in_array($r->query('is_featured'), ['yes', 'no'], true)) {
            $q->where('is_featured', $r->query('is_featured') === 'yes');
        }

        return $this->list($q, fn ($d, $mine) => [
            'id' => $d->id, 'title' => $d->title, 'calories' => $d->calories, 'carbs' => $d->carbs, 'protein' => $d->protein, 'fat' => $d->fat,
            'servings' => $d->servings, 'total_time' => $d->total_time, 'is_featured' => $d->is_featured ? 'yes' : 'no', 'status' => 'active',
            'ingredients' => (string) $d->ingredients, 'description' => (string) $d->description, 'diet_image' => Present::image($d->image),
            'is_premium' => (int) $d->is_premium, 'categorydiet_id' => $d->category_id, 'categorydiet_title' => (string) $d->category?->title,
            'is_favourite' => (int) in_array($d->id, $mine),
        ] + $this->dates($d), 'fitness_diet');
    }

    public function products(Request $r)
    {
        $q = $this->filter(FitnessProduct::where('is_active', true)->latest('id'), $r, ['productcategory_id' => 'category_id']);

        return $this->list($q, fn ($p) => [
            'id' => $p->id, 'title' => $p->title, 'description' => (string) $p->description, 'affiliate_link' => $p->affiliate_link, 'price' => $p->price,
            'productcategory_id' => $p->category_id, 'featured' => 'no', 'status' => 'active', 'product_image' => Present::image($p->image),
        ] + $this->dates($p));
    }

    public function favouriteWorkout(Request $r)
    {
        $d = $r->validate(['workout_id' => 'required|integer']);

        return $this->toggle(FitnessWorkout::where('is_active', true)->findOrFail($d['workout_id']), $r->user()->id);
    }

    public function favouriteDiet(Request $r)
    {
        $d = $r->validate(['diet_id' => 'required|integer']);

        return $this->toggle(FitnessDiet::where('is_active', true)->findOrFail($d['diet_id']), $r->user()->id);
    }

    public function notices()
    {
        $me = $this->maybeUser()?->id;
        $list = FitnessNotice::with(['readers' => fn ($q) => $q->whereKey($me)])->latest('id')->limit(self::PAGE_SIZE)->get();

        return [
            'notification_data' => $list->map(fn ($n) => [
                'id' => (string) $n->id, 'read_at' => $n->readers->first()?->pivot->read_at, 'created_at' => $n->created_at->diffForHumans(), 'image' => null,
                'data' => ['id' => $n->id, 'push_notification_id' => $n->id, 'type' => 'message', 'subject' => $n->subject, 'message' => $n->message, 'image' => $n->image ? Present::image($n->image) : null],
            ]),
            'all_unread_count' => $list->filter(fn ($n) => $n->readers->isEmpty())->count(),
        ];
    }

    public function readNotice(Request $r)
    {
        FitnessNotice::findOrFail((int) $r->query('id'))->readers()->syncWithoutDetaching([$r->user()->id => ['read_at' => now()]]);

        return $this->notices();
    }

    // ---- helpers ----

    private function toggle(Model $item, int $user)
    {
        $added = $item->favouritedBy()->toggle([$user])['attached'];

        return $this->ok($added ? 'Added to favourites' : 'Removed from favourites');
    }

    private function termQuery(string $kind): Builder
    {
        return FitnessTerm::where('kind', $kind)->where('is_active', true)->orderBy('sort')->orderBy('id');
    }

    private function workoutQuery(): Builder
    {
        return FitnessWorkout::with(['level', 'workoutType'])->where('is_active', true);
    }

    /** "3", "3,5" or, when nothing is chosen, "null". */
    private function ids(Request $r, string $key): array
    {
        return array_filter(explode(',', $r->string($key)), 'ctype_digit');
    }

    private function filter(Builder $q, Request $r, array $columns): Builder
    {
        foreach ($columns as $key => $column) {
            if ($ids = $this->ids($r, $key)) {
                $q->whereIn($column, $ids);
            }
        }
        $title = trim($r->string('title'));

        return $title === '' ? $q : $q->where('title', 'like', '%'.addcslashes($title, '%_\\').'%');
    }

    /** Page shape of this mini app. $item names the favourites table to look in, if the list has hearts. */
    private function list(Builder $q, callable $map, ?string $item = null): array
    {
        $p = $q->paginate(self::PAGE_SIZE);
        $mine = $item ? $this->favourites($item, $p->getCollection()) : [];

        return [
            'pagination' => ['total_items' => $p->total(), 'per_page' => $p->perPage(), 'currentPage' => $p->currentPage(), 'totalPages' => $p->lastPage()],
            'data' => $p->getCollection()->map(fn ($x) => $map($x, $mine))->values(),
        ];
    }

    private function favourites(string $item, $rows): array
    {
        $me = $this->maybeUser();

        return $me ? DB::table("{$item}_favourites")->where('user_id', $me->id)->whereIn("{$item}_id", $rows->pluck('id'))->pluck("{$item}_id")->all() : [];
    }

    private function term(FitnessTerm $t): array
    {
        return ['id' => $t->id, 'title' => $t->title, 'status' => 'active', 'description' => '', 'rate' => $t->sort, self::PICTURE[$t->kind] => Present::image($t->image)] + $this->dates($t);
    }

    private function presentWorkout(FitnessWorkout $w, array $mine): array
    {
        return [
            'id' => $w->id, 'title' => $w->title, 'status' => 'active', 'is_premium' => (int) $w->is_premium, 'description' => (string) $w->description,
            'level_id' => $w->level_id, 'level_title' => (string) $w->level?->title, 'level_rate' => $w->level?->sort,
            'workout_type_id' => $w->workout_type_id, 'workout_type_title' => (string) $w->workoutType?->title,
            'workout_image' => Present::image($w->image), 'is_favourite' => (int) in_array($w->id, $mine),
        ] + $this->dates($w);
    }

    private function presentExercise(FitnessExercise $e): array
    {
        $text = fn ($v) => (string) ($v ?? '');
        $video = $text($e->video_url);
        // The app opens its YouTube player only for the short kind of address.
        if (preg_match('~(?:youtube\.com/(?:watch\?(?:.*&)?v=|embed/|shorts/)|youtu\.be/)([\w-]{11})~', $video, $m)) {
            $video = "https://youtu.be/{$m[1]}";
        }

        return [
            'id' => $e->id, 'title' => $e->title, 'status' => 'active', 'is_premium' => (int) $e->is_premium, 'exercise_image' => Present::image($e->image),
            'video_type' => str_contains($video, 'youtu.be') ? 'youtube' : 'custom_url', 'video_url' => $video,
            'bodypart_name' => $e->bodyParts->map(fn ($b) => ['id' => $b->id, 'title' => $b->title, 'bodypart_image' => Present::image($b->image)])->values(),
            'type' => $e->type, 'based' => $e->based,
            // The app splits this into three numbers, so it is never empty.
            'duration' => $e->duration ?: '00:01:00',
            // All text. A time of 0 would never end in the app's timer.
            'sets' => $e->type === 'sets' ? collect($e->sets ?: [[]])->values()->map(fn ($s) => [
                'reps' => $text($s['reps'] ?? 10), 'time' => (string) max(1, (int) ($s['time'] ?? 30)), 'rest' => (string) max(0, (int) ($s['rest'] ?? 0)), 'weight' => $text($s['weight'] ?? ''),
            ]) : [],
            'equipment_id' => $e->equipment_id, 'equipment_title' => $text($e->equipment?->title), 'equipment_image' => Present::image($e->equipment?->image),
            'level_id' => $e->level_id, 'level_title' => $text($e->level?->title),
            'instruction' => $text($e->instruction), 'tips' => $text($e->tips),
        ] + $this->dates($e);
    }

    private function dates(Model $m): array
    {
        return ['created_at' => $m->created_at->toIso8601String(), 'updated_at' => $m->updated_at->toIso8601String()];
    }
}
