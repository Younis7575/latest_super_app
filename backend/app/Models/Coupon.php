<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Coupon extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'discount' => 'float',
            'min_order_amount' => 'float',
            'max_coupon_amount' => 'float',
            'percentage' => 'boolean',
            'for_delivery' => 'boolean',
            'is_active' => 'boolean',
            'expires_on' => 'date',
        ];
    }

    public function vendorType(): BelongsTo
    {
        return $this->belongsTo(VendorType::class);
    }

    public function vendor(): BelongsTo
    {
        return $this->belongsTo(Vendor::class);
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }

    public function isExpired(): bool
    {
        return $this->expires_on->endOfDay()->isPast();
    }

    /** How often this customer may still use it. */
    public function usesLeft(?User $user): int
    {
        if ($this->times === null) {
            return 999;
        }
        $used = $user ? $this->orders()->where('user_id', $user->id)->where('status', '!=', 'cancelled')->count() : 0;

        return max(0, $this->times - $used);
    }
}
