<?php

namespace Database\Seeders\Apps;

use App\Models;
use App\Models\FitnessTerm;
use Database\Seeders\Art;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

/** Made-up exercises, workouts, diets and shop items. */
class FitnessSeeder extends Seeder
{
    // A short sample clip from the Flutter documentation.
    private const CLIP = 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';

    public function run(): void
    {
        if (FitnessTerm::exists()) {
            return;
        }
        DB::transaction(function () {
            $n = 0;
            $term = function (string $kind, string $title, string $art) use (&$n) {
                return FitnessTerm::create(['kind' => $kind, 'title' => $title, 'image' => $this->picture($art), 'sort' => ++$n])->id;
            };
            [$chest, $arms, $legs, $core] = [$term('body_part', 'Chest', 'fit-chest'), $term('body_part', 'Arms', 'fit-arms'), $term('body_part', 'Legs', 'fit-legs'), $term('body_part', 'Core', 'fit-core')];
            [$none, $dumbbell, $mat] = [$term('equipment', 'No equipment', 'fit-none'), $term('equipment', 'Dumbbells', 'fit-dumbbell'), $term('equipment', 'Exercise mat', 'fit-mat')];
            $n = 0;
            [$easy, $medium, $hard] = [$term('level', 'Beginner', 'fit-level1'), $term('level', 'Intermediate', 'fit-level2'), $term('level', 'Advanced', 'fit-level3')];
            [$strength, $cardio] = [$term('workout_type', 'Strength', 'fit-strength'), $term('workout_type', 'Cardio', 'fit-cardio')];

            $sets = fn (int $count, int $reps, int $time, string $kg = '') => array_fill(0, $count, ['reps' => (string) $reps, 'time' => (string) $time, 'rest' => '15', 'weight' => $kg]);
            $ex = [];
            foreach ([
                ['Push up', 'fit-chest', 'sets', 'reps', null, $sets(3, 10, 30), $none, $easy, [$chest, $arms], 'Keep your body in one straight line. Lower your chest, then push back up.'],
                ['Dumbbell curl', 'fit-arms', 'sets', 'reps', null, $sets(3, 12, 40, '5'), $dumbbell, $medium, [$arms], 'Keep your elbows at your sides and lift slowly.'],
                ['Squat', 'fit-legs', 'sets', 'reps', null, $sets(4, 12, 40), $none, $easy, [$legs], 'Sit back as if on a chair, then stand up.'],
                ['Mountain climber', 'fit-cardio', 'sets', 'time', null, $sets(3, 20, 30), $mat, $hard, [$core, $legs], 'From a push up position, bring your knees forward in turn.'],
                ['Plank', 'fit-core', 'duration', 'time', '00:01:00', null, $mat, $medium, [$core], 'Rest on your forearms and hold your body straight.'],
                ['Jog in place', 'fit-cardio', 'duration', 'time', '00:03:00', null, $none, $easy, [$legs], 'Lift your knees and keep a steady pace.'],
            ] as [$title, $art, $type, $based, $duration, $list, $equipment, $level, $parts, $how]) {
                $e = Models\FitnessExercise::create(['title' => $title, 'image' => $this->picture($art), 'video_url' => self::CLIP, 'type' => $type, 'based' => $based, 'duration' => $duration, 'sets' => $list,
                    'equipment_id' => $equipment, 'level_id' => $level, 'instruction' => "<p>{$how}</p>", 'tips' => '<p>Warm up first and stop if anything hurts.</p>']);
                $e->bodyParts()->attach($parts);
                $ex[$title] = $e->id;
            }

            foreach ([
                ['First week', 'fit-strength', $easy, $strength, [['Push up', 'Squat'], [], ['Plank', 'Jog in place']]],
                ['Stronger arms', 'fit-arms', $medium, $strength, [['Dumbbell curl', 'Push up'], ['Dumbbell curl', 'Plank']]],
                ['Quick sweat', 'fit-cardio', $hard, $cardio, [['Jog in place', 'Mountain climber', 'Squat']]],
            ] as [$title, $art, $level, $type, $days]) {
                $w = Models\FitnessWorkout::create(['title' => $title, 'image' => $this->picture($art), 'level_id' => $level, 'workout_type_id' => $type, 'description' => 'Demo workout. Change it in the admin panel.']);
                foreach ($days as $i => $list) {
                    $day = $w->days()->create(['sequence' => $i + 1, 'is_rest' => ! $list]);
                    foreach ($list as $j => $name) {
                        $day->exercises()->create(['fitness_exercise_id' => $ex[$name], 'sequence' => $j + 1]);
                    }
                }
            }

            [$light, $morning] = [$term('diet_category', 'Light meals', 'fit-salad'), $term('diet_category', 'Breakfast', 'fit-breakfast')];
            foreach ([
                ['Green salad', 'fit-salad', $light, 180, 12, 5, 9, '10 min', true, ['Lettuce', 'Cucumber', 'Olive oil', 'Lemon']],
                ['Oats with fruit', 'fit-breakfast', $morning, 320, 54, 11, 6, '8 min', true, ['Oats', 'Milk', 'Banana', 'Honey']],
                ['Chicken noodle bowl', 'fit-bowl', $light, 430, 48, 32, 11, '25 min', false, ['Noodles', 'Chicken breast', 'Carrot', 'Spring onion']],
                ['Boiled eggs and toast', 'fit-breakfast', $morning, 290, 26, 17, 12, '12 min', false, ['Two eggs', 'Brown bread', 'Black pepper']],
            ] as [$title, $art, $category, $kcal, $carbs, $protein, $fat, $time, $top, $items]) {
                Models\FitnessDiet::create(['title' => $title, 'image' => $this->picture($art), 'category_id' => $category, 'calories' => $kcal, 'carbs' => $carbs, 'protein' => $protein, 'fat' => $fat, 'servings' => 1, 'total_time' => $time,
                    'is_featured' => $top, 'ingredients' => '<ul><li>'.implode('</li><li>', $items).'</li></ul>', 'description' => '<p>Demo recipe.</p>']);
            }

            [$gear, $drink] = [$term('product_category', 'Gear', 'fit-gear'), $term('product_category', 'Bottles', 'fit-bottle')];
            foreach ([['Pair of dumbbells', 'fit-dumbbell', $gear, 35], ['Exercise mat', 'fit-mat', $gear, 18], ['Water bottle', 'fit-bottle', $drink, 9]] as [$title, $art, $category, $price]) {
                Models\FitnessProduct::create(['title' => $title, 'image' => $this->picture($art), 'category_id' => $category, 'price' => $price, 'affiliate_link' => 'https://example.com/', 'description' => '<p>Demo product. Put the seller\'s page in the admin panel.</p>']);
            }
            Models\FitnessNotice::create(['subject' => 'Welcome to Fitness', 'message' => 'Pick a workout and start with the first day.']);
        });
    }

    private function picture(string $art): string
    {
        Storage::disk('public')->put($path = 'fitness/'.Art::name($art), Art::read($art));

        return $path;
    }
}
