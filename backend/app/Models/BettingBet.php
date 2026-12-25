<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BettingBet extends Model
{
    // The numbers the app shows as Pending, Won, Refunded and Lost.
    public const PENDING = 0;

    public const WON = 1;

    public const REFUNDED = 2;

    public const LOST = -1;

    protected $guarded = [];

    protected function casts(): array
    {
        return ['stake' => 'float', 'ratio' => 'float', 'payout' => 'float', 'balance_after' => 'float', 'status' => 'integer', 'settled_at' => 'datetime'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    public function match(): BelongsTo
    {
        return $this->belongsTo(BettingMatch::class, 'betting_match_id');
    }

    public function question(): BelongsTo
    {
        return $this->belongsTo(BettingQuestion::class, 'betting_question_id');
    }

    public function option(): BelongsTo
    {
        return $this->belongsTo(BettingOption::class, 'betting_option_id');
    }
}
