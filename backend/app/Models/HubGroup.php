<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class HubGroup extends Model
{
    protected $guarded = [];

    public function app(): BelongsTo
    {
        return $this->belongsTo(HubApp::class, 'hub_app_id');
    }

    public function items(): HasMany
    {
        return $this->hasMany(HubItem::class);
    }
}
