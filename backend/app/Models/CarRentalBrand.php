<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CarRentalBrand extends Model
{
    protected $table = 'carrental_brands';

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }
}
