<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CarRentalFacility extends Model
{
    protected $table = 'carrental_facilities';

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }
}
