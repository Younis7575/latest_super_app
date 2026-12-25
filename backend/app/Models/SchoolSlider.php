<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SchoolSlider extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }
}
