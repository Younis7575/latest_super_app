<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BettingMatch extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['starts_at' => 'datetime', 'ends_at' => 'datetime', 'is_active' => 'boolean'];
    }

    public function league(): BelongsTo
    {
        return $this->belongsTo(BettingLeague::class, 'betting_league_id');
    }

    public function questions(): HasMany
    {
        return $this->hasMany(BettingQuestion::class);
    }

    public function bets(): HasMany
    {
        return $this->hasMany(BettingBet::class);
    }

    public function getTitleAttribute(): string
    {
        return "{$this->team_1} - {$this->team_2}";
    }

    /** What customers can bet on now. */
    public function scopeOpen(Builder $q): void
    {
        $q->where('is_active', true)->where('ends_at', '>', now())
            ->whereHas('league', fn ($l) => $l->where('is_active', true)->whereHas('category', fn ($c) => $c->where('is_active', true)))
            ->whereHas('questions', fn ($x) => $x->where('status', BettingQuestion::OPEN)->whereHas('options', fn ($o) => $o->where('is_active', true)));
    }
}
