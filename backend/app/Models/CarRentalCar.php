<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class CarRentalCar extends Model
{
    protected $table = 'carrental_cars';

    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'images' => 'array', 'gallery' => 'array', 'facility_ids' => 'array', 'has_ac' => 'boolean', 'is_automatic' => 'boolean', 'per_hour' => 'boolean',
            'is_published' => 'boolean', 'is_featured' => 'boolean', 'price' => 'float', 'price_with_driver' => 'float', 'lat' => 'float', 'lng' => 'float',
        ];
    }

    public function owner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'owner_id')->withTrashed();
    }

    public function type(): BelongsTo
    {
        return $this->belongsTo(CarRentalType::class, 'type_id');
    }

    public function brand(): BelongsTo
    {
        return $this->belongsTo(CarRentalBrand::class, 'brand_id');
    }

    public function city(): BelongsTo
    {
        return $this->belongsTo(CarRentalCity::class, 'city_id');
    }

    public function bookings(): HasMany
    {
        return $this->hasMany(CarRentalBooking::class, 'car_id');
    }

    /** What customers may find: published by the owner, whose account is still on. */
    public function scopeOnOffer(Builder $q): void
    {
        $q->where('is_published', true)->whereHas('owner', fn ($o) => $o->where('is_active', true)->whereNull('deleted_at'));
    }

    /** An owner manages only their own cars, an admin all of them. */
    public function scopeManagedBy(Builder $q, User $u): void
    {
        $q->when($u->role !== 'admin', fn ($w) => $w->where('owner_id', $u->id));
    }
}
