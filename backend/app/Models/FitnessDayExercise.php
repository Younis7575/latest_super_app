<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FitnessDayExercise extends Model
{
    protected $guarded = [];

    public function exercise(): BelongsTo
    {
        return $this->belongsTo(FitnessExercise::class, 'fitness_exercise_id');
    }
}
