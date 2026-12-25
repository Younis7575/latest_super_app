<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BikeRental extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['starts_on' => 'date', 'ends_on' => 'date'];
    }

    public function bike(): BelongsTo
    {
        return $this->belongsTo(BikeBike::class, 'bike_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    /** Rentals that keep the bike busy on any day from $from to $to. */
    public function scopeBusy(Builder $q, string $from, string $to): void
    {
        $q->where('status', 'booked')->whereDate('starts_on', '<=', $to)->whereDate('ends_on', '>=', $from);
    }
}
