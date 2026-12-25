<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class FitnessWorkoutDay extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_rest' => 'boolean'];
    }

    public function workout(): BelongsTo
    {
        return $this->belongsTo(FitnessWorkout::class, 'fitness_workout_id');
    }

    public function exercises(): HasMany
    {
        return $this->hasMany(FitnessDayExercise::class)->orderBy('sequence');
    }
}
