<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LoyaltyPointReport extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'points' => 'float',
            'amount' => 'float',
            'is_credit' => 'boolean',
        ];
    }

    public function loyaltyPoint(): BelongsTo
    {
        return $this->belongsTo(LoyaltyPoint::class);
    }

    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }
}
