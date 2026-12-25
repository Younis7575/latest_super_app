<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TaxiOrder extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'base_fare' => 'float',
            'distance_fare' => 'float',
            'time_fare' => 'float',
            'trip_distance' => 'float',
            'trip_time' => 'float',
            'rejected_by' => 'array',
        ];
    }

    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }

    public function vehicleType(): BelongsTo
    {
        return $this->belongsTo(VehicleType::class);
    }
}
