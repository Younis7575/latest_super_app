<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CarRentalCity extends Model
{
    protected $table = 'carrental_cities';

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }
}
