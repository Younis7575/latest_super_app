<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class OrderOffer extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['alert' => 'array', 'expires_at' => 'datetime'];
    }
}
