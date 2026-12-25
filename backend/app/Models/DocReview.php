<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DocReview extends Model
{
    protected $guarded = [];

    public function doctor(): BelongsTo
    {
        return $this->belongsTo(DocDoctor::class, 'doc_doctor_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }
}
