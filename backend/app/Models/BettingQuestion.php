<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BettingQuestion extends Model
{
    public const OPEN = 'open';

    public const CLOSED = 'closed';

    public const SETTLED = 'settled';

    public const CANCELLED = 'cancelled';

    protected $guarded = [];

    protected function casts(): array
    {
        return ['settled_at' => 'datetime'];
    }

    public function match(): BelongsTo
    {
        return $this->belongsTo(BettingMatch::class, 'betting_match_id');
    }

    public function options(): HasMany
    {
        return $this->hasMany(BettingOption::class);
    }

    public function winner(): BelongsTo
    {
        return $this->belongsTo(BettingOption::class, 'winning_option_id');
    }

    public function bets(): HasMany
    {
        return $this->hasMany(BettingBet::class);
    }

    /** The result is in and the money has moved. Nothing may change after this. */
    public function isFinal(): bool
    {
        return in_array($this->status, [self::SETTLED, self::CANCELLED], true);
    }
}
