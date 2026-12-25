<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ConReview extends Model
{
    protected $guarded = [];

    public function lawyer(): BelongsTo
    {
        return $this->belongsTo(ConLawyer::class, 'con_lawyer_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }
}
