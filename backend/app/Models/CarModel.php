<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CarModel extends Model
{
    protected $guarded = [];

    public function carMake(): BelongsTo
    {
        return $this->belongsTo(CarMake::class);
    }
}
