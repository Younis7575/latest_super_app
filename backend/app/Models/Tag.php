<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Tag extends Model
{
    protected $guarded = [];

    public function vendorType(): BelongsTo
    {
        return $this->belongsTo(VendorType::class);
    }
}
