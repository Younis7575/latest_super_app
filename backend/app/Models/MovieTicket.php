<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class MovieTicket extends Model
{
    protected $guarded = [];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function movie(): BelongsTo
    {
        return $this->belongsTo(Movie::class);
    }

    public function cinemaRoom(): BelongsTo
    {
        return $this->belongsTo(CinemaRoom::class);
    }

    public function seats(): HasMany
    {
        return $this->hasMany(MovieTicketSeat::class);
    }
}
