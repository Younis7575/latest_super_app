<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BikeFavourite extends Model
{
    protected $guarded = [];

    public function bike(): BelongsTo
    {
        return $this->belongsTo(BikeBike::class, 'bike_id');
    }
}
