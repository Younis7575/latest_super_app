<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CarRentalCoupon extends Model
{
    protected $table = 'carrental_coupons';

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean', 'expires_on' => 'date', 'amount' => 'float'];
    }
}
