<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class HubCall extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['video' => 'boolean', 'answered_at' => 'datetime', 'ended_at' => 'datetime'];
    }

    public function caller(): BelongsTo
    {
        return $this->belongsTo(User::class, 'caller_id');
    }

    public function callee(): BelongsTo
    {
        return $this->belongsTo(User::class, 'callee_id');
    }
}
