<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CarRentalNotice extends Model
{
    protected $table = 'carrental_notices';

    protected $guarded = [];

    protected function casts(): array
    {
        return [];
    }
}
