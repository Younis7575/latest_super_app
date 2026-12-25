<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ConPost extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }

    public function lawyer(): BelongsTo
    {
        return $this->belongsTo(ConLawyer::class, 'con_lawyer_id');
    }
}
