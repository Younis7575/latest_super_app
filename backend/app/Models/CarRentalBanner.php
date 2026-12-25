<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CarRentalBanner extends Model
{
    protected $table = 'carrental_banners';

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }
}
