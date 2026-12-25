<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class HubMember extends Model
{
    protected $guarded = [];

    public function app(): BelongsTo
    {
        return $this->belongsTo(HubApp::class, 'hub_app_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
