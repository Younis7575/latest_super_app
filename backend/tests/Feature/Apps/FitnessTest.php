<?php

namespace Tests\Feature\Apps;

use App\Filament\Resources\FitnessExerciseResource\Pages\ManageFitnessExercises;
use App\Filament\Resources\FitnessWorkoutResource\Pages\ManageFitnessWorkouts;
use App\Models;
use App\Models\User;
use Filament\Actions\Testing\TestAction;
use Filament\Forms\Components\Repeater;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use Tests\TestCase;

class FitnessTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        cache()->flush();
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

    public function test_home_and_lists(): void
    {
        $home = $this->getJson('/api/dashboard-detail')->assertOk()->assertJsonCount(4, 'bodypart')->assertJsonCount(3, 'equipment')->assertJsonCount(3, 'level')->assertJsonCount(3, 'workout')->json();
        $this->assertIsInt($home['level'][0]['rate']);
        foreach (['bodypart' => 'bodypart_image', 'equipment' => 'equipment_image', 'level' => 'level_image', 'workout' => 'workout_image'] as $list => $picture) {
            $this->assertStringStartsWith('http', $home[$list][0][$picture]);
        }
        foreach (['bodypart-list' => 4, 'equipment-list' => 3, 'level-list' => 3, 'workouttype-list' => 2, 'categorydiet-list' => 2, 'productcategory-list' => 2] as $path => $count) {
            $this->getJson("/api/{$path}?page=1")->assertOk()->assertJsonCount($count, 'data')->assertJsonPath('pagination.totalPages', 1)->assertJsonPath('pagination.currentPage', 1);
        }
        $this->getJson('/api/bodypart-list?page=2')->assertJsonCount(0, 'data');

        Models\FitnessTerm::where('title', 'Chest')->update(['is_active' => false]);
        $this->getJson('/api/bodypart-list')->assertJsonCount(3, 'data');
    }

    public function test_exercises(): void
    {
        $this->getJson('/api/exercise-list?page=1')->assertJsonCount(6, 'data');
        $id = fn ($t) => Models\FitnessTerm::where('title', $t)->value('id');
        $this->getJson("/api/exercise-list?bodypart_id={$id('Core')}&page=1")->assertJsonCount(2, 'data');
        $this->getJson("/api/exercise-list?equipment_id={$id('Dumbbells')},{$id('No equipment')}&page=1")->assertJsonCount(4, 'data');
        $this->getJson("/api/exercise-list?level_ids={$id('Advanced')}&page=1")->assertJsonCount(1, 'data');
        $this->getJson('/api/exercise-list?equipment_id=null&page=1')->assertJsonCount(6, 'data');
        $this->getJson('/api/exercise-list?title=squ')->assertJsonCount(1, 'data');
        $this->getJson('/api/exercise-list?title=%25')->assertJsonCount(0, 'data');

        $e = Models\FitnessExercise::where('title', 'Push up')->first();
        $d = $this->getJson("/api/exercise-detail?id={$e->id}")->assertOk()->assertJsonCount(3, 'data.sets')->assertJsonCount(2, 'data.bodypart_name')->json('data');
        $this->assertSame(['reps' => '10', 'time' => '30', 'rest' => '15', 'weight' => ''], $d['sets'][0]);
        $this->assertSame('sets', $d['type']);
        $e->update(['video_url' => 'https://www.youtube.com/watch?v=abcdefghijk&t=5', 'equipment_id' => null, 'sets' => null]);
        $this->getJson("/api/exercise-detail?id={$e->id}")->assertJsonPath('data.video_url', 'https://youtu.be/abcdefghijk')->assertJsonPath('data.equipment_title', '')->assertJsonPath('data.sets.0.time', '30');
        $this->getJson('/api/exercise-detail?id='.Models\FitnessExercise::where('title', 'Plank')->value('id'))->assertJsonPath('data.duration', '00:01:00')->assertJsonPath('data.sets', []);
        $e->update(['is_active' => false]);
        $this->getJson("/api/exercise-detail?id={$e->id}")->assertNotFound();
    }

    public function test_workouts_and_days(): void
    {
        $id = fn ($t) => Models\FitnessTerm::where('title', $t)->value('id');
        $this->getJson('/api/workout-list?page=1')->assertJsonCount(3, 'data');
        $this->getJson("/api/workout-list?workout_type_id={$id('Cardio')}")->assertJsonCount(1, 'data');
        $this->getJson("/api/workout-list?level_ids={$id('Beginner')},{$id('Intermediate')}")->assertJsonCount(2, 'data');
        $w = Models\FitnessWorkout::where('title', 'First week')->first();
        $days = $this->getJson("/api/workout-detail?id={$w->id}")->assertOk()->assertJsonPath('data.level_title', 'Beginner')->assertJsonCount(3, 'workoutday')->assertJsonPath('workoutday.1.is_rest', 1)->json('workoutday');
        $this->getJson("/api/workoutday-exercise-list?workout_day_id={$days[0]['id']}")->assertJsonCount(2, 'data')->assertJsonPath('data.0.exercise_title', 'Push up')->assertJsonPath('data.0.exercise.type', 'sets');
        $this->getJson("/api/workoutday-exercise-list?workout_day_id={$days[1]['id']}")->assertOk()->assertJsonCount(0, 'data');
        $w->update(['is_active' => false]);
        $this->getJson("/api/workout-detail?id={$w->id}")->assertNotFound();
        $this->getJson("/api/workoutday-exercise-list?workout_day_id={$days[0]['id']}")->assertNotFound();
    }

    public function test_diets_products_and_favourites(): void
    {
        $this->getJson('/api/diet-list?is_featured=yes&page=1')->assertJsonCount(2, 'data')->assertJsonPath('data.0.is_featured', 'yes')->assertJsonPath('data.0.calories', '320');
        $this->getJson('/api/diet-list?is_featured=no&page=1')->assertJsonCount(2, 'data');
        $this->getJson('/api/diet-list?title=salad')->assertJsonCount(1, 'data');
        $diet = Models\FitnessDiet::where('title', 'Green salad')->first();
        $this->getJson("/api/diet-list?categorydiet_id={$diet->category_id}&page=1")->assertJsonCount(2, 'data');
        $p = $this->getJson('/api/product-list?page=1')->assertJsonCount(3, 'data')->json('data.0');
        $this->assertIsInt($p['price']);
        $this->getJson("/api/product-list?productcategory_id={$p['productcategory_id']}")->assertJsonCount(1, 'data');

        foreach (['get-favourite-diet', 'get-favourite-workout'] as $path) {
            $this->getJson("/api/{$path}?page=1")->assertStatus(401);
        }
        $this->postJson('/api/set-favourite-diet', ['diet_id' => $diet->id])->assertStatus(401);
        $w = Models\FitnessWorkout::first();
        $this->as('customer@superapp.test')->postJson('/api/set-favourite-diet', ['diet_id' => $diet->id, 'user_id' => 1])->assertOk()->assertJsonPath('message', 'Added to favourites');
        $this->postJson('/api/set-favourite-workout', ['workout_id' => $w->id])->assertOk();
        $this->postJson('/api/set-favourite-workout', ['workout_id' => 999])->assertNotFound();
        $this->getJson('/api/get-favourite-diet?page=1')->assertJsonCount(1, 'data')->assertJsonPath('data.0.is_favourite', 1);
        $this->getJson('/api/get-favourite-workout?page=1')->assertJsonPath('data.0.id', $w->id);
        $this->assertSame(1, collect($this->getJson('/api/dashboard-detail')->json('workout'))->sum('is_favourite'));
        $this->as('driver@gmail.com')->getJson('/api/get-favourite-diet?page=1')->assertJsonCount(0, 'data');
        $this->assertSame(0, collect($this->getJson('/api/diet-list')->json('data'))->sum('is_favourite'));
        $this->as('customer@superapp.test')->postJson('/api/set-favourite-diet', ['diet_id' => $diet->id])->assertJsonPath('message', 'Removed from favourites');
        $this->getJson('/api/get-favourite-diet?page=1')->assertJsonCount(0, 'data');
    }

    public function test_messages_are_read_per_person(): void
    {
        // The app sends the four letters "null" as its body.
        $post = fn () => $this->call('POST', '/api/notification-list', [], [], [], $this->transformHeadersToServerVars(['Content-Type' => 'application/json; charset=utf-8', 'Accept' => 'application/json'] + $this->defaultHeaders), 'null');
        $id = $post()->assertOk()->assertJsonPath('all_unread_count', 1)->assertJsonPath('notification_data.0.read_at', null)->json('notification_data.0.id');
        $this->assertIsString($id);
        $this->getJson("/api/notification-detail?id={$id}")->assertStatus(401);
        $read = $this->as('customer@superapp.test')->getJson("/api/notification-detail?id={$id}")->assertOk()->assertJsonPath('all_unread_count', 0)->json('notification_data.0.read_at');
        $this->assertIsString($read);
        $this->as('driver@gmail.com');
        $post()->assertJsonPath('all_unread_count', 1);
    }

    public function test_admin_changes_reach_the_app(): void
    {
        $this->actingAs((User::where('role', 'admin')->first() ?? User::create(['name' => 'A', 'email' => 'a@a.test', 'password' => 'password', 'role' => 'admin']))->fresh());
        $undo = Repeater::fake();
        $level = Models\FitnessTerm::where('kind', 'level')->value('id');
        $type = Models\FitnessTerm::where('kind', 'workout_type')->value('id');
        Livewire::test(ManageFitnessExercises::class)->callAction('create', ['title' => 'Lunge', 'type' => 'sets', 'based' => 'reps', 'level_id' => $level, 'sets' => [['reps' => 8, 'time' => 25, 'rest' => 10, 'weight' => null]], 'is_active' => true])->assertHasNoActionErrors();
        Livewire::test(ManageFitnessExercises::class)->callAction('create', ['title' => 'Bad', 'type' => 'duration', 'duration' => '90'])->assertHasActionErrors(['duration']);
        $e = Models\FitnessExercise::where('title', 'Lunge')->first();
        Livewire::test(ManageFitnessWorkouts::class)->callAction('create', ['title' => 'New plan', 'level_id' => $level, 'workout_type_id' => $type, 'is_active' => true, 'days' => [['is_rest' => false, 'exercises' => [['fitness_exercise_id' => $e->id]]], ['is_rest' => true, 'exercises' => []]]])->assertHasNoActionErrors();
        $undo();
        $w = Models\FitnessWorkout::where('title', 'New plan')->first();
        $days = $this->getJson("/api/workout-detail?id={$w->id}")->assertJsonCount(2, 'workoutday')->json('workoutday');
        $this->getJson("/api/workoutday-exercise-list?workout_day_id={$days[0]['id']}")->assertJsonPath('data.0.exercise_title', 'Lunge')->assertJsonPath('data.0.exercise.sets.0.time', '25');
        foreach ([[ManageFitnessWorkouts::class, Models\FitnessWorkout::first()], [ManageFitnessExercises::class, Models\FitnessExercise::first()]] as [$page, $record]) {
            Livewire::test($page)->callAction(TestAction::make('edit')->table($record), ['title' => 'Renamed'])->assertHasNoActionErrors();
            $this->assertSame('Renamed', $record->fresh()->title);
        }
    }
}
