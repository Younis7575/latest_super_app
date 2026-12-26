<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PackageTypePricing extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'base_price' => 'float',
            'size_price' => 'float',
            'price_per_kg' => 'boolean',
            'distance_price' => 'float',
            'price_per_km' => 'boolean',
            'is_active' => 'boolean',
            'auto_assignment' => 'boolean',
            'field_required' => 'boolean',
        ];
    }

    public function vendor(): BelongsTo
    {
        return $this->belongsTo(Vendor::class);
    }

    public function packageType(): BelongsTo
    {
        return $this->belongsTo(PackageType::class);
    }
}
