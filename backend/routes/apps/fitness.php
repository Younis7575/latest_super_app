<?php

use App\Http\Controllers\Api\Apps\FitnessController as Fitness;
use Illuminate\Support\Facades\Route;

Route::get('dashboard-detail', [Fitness::class, 'home']);
foreach (['bodypart-list' => 'body_part', 'equipment-list' => 'equipment', 'level-list' => 'level', 'workouttype-list' => 'workout_type', 'categorydiet-list' => 'diet_category', 'productcategory-list' => 'product_category'] as $path => $kind) {
    Route::get($path, [Fitness::class, 'terms'])->defaults('kind', $kind);
}
Route::get('exercise-list', [Fitness::class, 'exercises']);
Route::get('exercise-detail', [Fitness::class, 'exercise']);
Route::get('workout-list', [Fitness::class, 'workouts']);
Route::get('workout-detail', [Fitness::class, 'workout']);
Route::get('workoutday-exercise-list', [Fitness::class, 'day']);
Route::get('diet-list', [Fitness::class, 'diets']);
Route::get('product-list', [Fitness::class, 'products']);
Route::post('notification-list', [Fitness::class, 'notices']);

Route::middleware(['auth:sanctum', 'active'])->group(function () {
    Route::get('get-favourite-workout', [Fitness::class, 'workouts'])->defaults('favourite', true);
    Route::get('get-favourite-diet', [Fitness::class, 'diets'])->defaults('favourite', true);
    Route::post('set-favourite-workout', [Fitness::class, 'favouriteWorkout']);
    Route::post('set-favourite-diet', [Fitness::class, 'favouriteDiet']);
    Route::get('notification-detail', [Fitness::class, 'readNotice']);
});
