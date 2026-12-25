<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class VehicleType extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'base_fare' => 'float',
            'distance_fare' => 'float',
            'time_fare' => 'float',
            'min_fare' => 'float',
            'is_active' => 'boolean',
        ];
    }
}
