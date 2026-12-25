<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class FitnessExercise extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['sets' => 'array', 'is_premium' => 'boolean', 'is_active' => 'boolean'];
    }

    public function bodyParts(): BelongsToMany
    {
        return $this->belongsToMany(FitnessTerm::class, 'fitness_exercise_body_part');
    }

    public function equipment(): BelongsTo
    {
        return $this->belongsTo(FitnessTerm::class);
    }

    public function level(): BelongsTo
    {
        return $this->belongsTo(FitnessTerm::class);
    }
}
