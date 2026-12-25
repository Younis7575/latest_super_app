<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class FitnessWorkout extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_premium' => 'boolean', 'is_active' => 'boolean'];
    }

    public function level(): BelongsTo
    {
        return $this->belongsTo(FitnessTerm::class);
    }

    public function workoutType(): BelongsTo
    {
        return $this->belongsTo(FitnessTerm::class);
    }

    public function days(): HasMany
    {
        return $this->hasMany(FitnessWorkoutDay::class)->orderBy('sequence');
    }

    public function favouritedBy(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'fitness_workout_favourites');
    }
}
