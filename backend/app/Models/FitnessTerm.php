<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** Body parts, equipment, levels, workout types, diet and product categories. */
class FitnessTerm extends Model
{
    public const KINDS = [
        'body_part' => 'Body part', 'equipment' => 'Equipment', 'level' => 'Level', 'workout_type' => 'Workout type',
        'diet_category' => 'Diet category', 'product_category' => 'Product category',
    ];

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }
}
