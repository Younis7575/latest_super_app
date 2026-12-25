<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BettingOption extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['ratio' => 'float', 'min_stake' => 'float', 'max_stake' => 'float', 'is_active' => 'boolean'];
    }

    public function question(): BelongsTo
    {
        return $this->belongsTo(BettingQuestion::class, 'betting_question_id');
    }

    public function bets(): HasMany
    {
        return $this->hasMany(BettingBet::class);
    }
}
