<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Builder;

class Vendor extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'latitude' => 'float',
            'longitude' => 'float',
            'base_delivery_fee' => 'float',
            'delivery_fee' => 'float',
            'delivery_range' => 'float',
            'tax' => 'float',
            'commission' => 'float',
            'min_order' => 'float',
            'max_order' => 'float',
            'charge_per_km' => 'boolean',
            'pickup' => 'boolean',
            'delivery' => 'boolean',
            'is_open' => 'boolean',
            'allow_schedule_order' => 'boolean',
            'featured' => 'boolean',
            'is_active' => 'boolean',
        ];
    }

    public function vendorType(): BelongsTo
    {
        return $this->belongsTo(VendorType::class);
    }

    public function categories(): BelongsToMany
    {
        return $this->belongsToMany(Category::class);
    }

    public function menus(): HasMany
    {
        return $this->hasMany(Menu::class);
    }

    public function products(): HasMany
    {
        return $this->hasMany(Product::class);
    }

    public function services(): HasMany
    {
        return $this->hasMany(Service::class);
    }

    public function packageTypePricings(): HasMany
    {
        return $this->hasMany(PackageTypePricing::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(Review::class);
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }

    public function managers(): HasMany
    {
        return $this->hasMany(User::class);
    }

    public function scopeActive(Builder $q): void
    {
        $q->where('vendors.is_active', true)
            ->whereHas('vendorType', fn ($t) => $t->where('is_active', true));
    }

    /** Adds a `distance` column in km. */
    public function scopeWithDistance(Builder $q, float $lat, float $lng): void
    {
        $q->select('vendors.*')->selectRaw(
            '6371 * acos(least(1, cos(radians(?)) * cos(radians(vendors.latitude)) * cos(radians(vendors.longitude) - radians(?)) + sin(radians(?)) * sin(radians(vendors.latitude)))) as distance',
            [$lat, $lng, $lat]
        );
    }
}
