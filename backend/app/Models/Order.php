<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Order extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'sub_total' => 'float',
            'discount' => 'float',
            'delivery_fee' => 'float',
            'tax' => 'float',
            'tax_rate' => 'float',
            'tip' => 'float',
            'commission' => 'float',
            'total' => 'float',
            'attachments' => 'array',
            'payer' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function vendor(): BelongsTo
    {
        return $this->belongsTo(Vendor::class);
    }

    public function driver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'driver_id');
    }

    public function deliveryAddress(): BelongsTo
    {
        return $this->belongsTo(DeliveryAddress::class);
    }

    public function paymentMethod(): BelongsTo
    {
        return $this->belongsTo(PaymentMethod::class);
    }

    public function coupon(): BelongsTo
    {
        return $this->belongsTo(Coupon::class);
    }

    public function packageType(): BelongsTo
    {
        return $this->belongsTo(PackageType::class);
    }

    public function products(): HasMany
    {
        return $this->hasMany(OrderProduct::class);
    }

    public function orderService(): HasOne
    {
        return $this->hasOne(OrderService::class);
    }

    public function stops(): HasMany
    {
        return $this->hasMany(OrderStop::class);
    }

    public function statuses(): HasMany
    {
        return $this->hasMany(OrderStatus::class);
    }

    public function taxiOrder(): HasOne
    {
        return $this->hasOne(TaxiOrder::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(Review::class);
    }

    public const FINAL = ['delivered', 'cancelled', 'failed'];

    public function isTaxi(): bool
    {
        return $this->type === 'taxi';
    }

    public function isFinished(): bool
    {
        return in_array($this->status, self::FINAL, true);
    }
}
