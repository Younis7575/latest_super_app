<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CarRentalType extends Model
{
    protected $table = 'carrental_types';

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }
}
