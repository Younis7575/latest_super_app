<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class HubItem extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['meta' => 'array', 'price' => 'float', 'old_price' => 'float', 'lat' => 'float', 'lng' => 'float', 'starts_at' => 'datetime', 'ends_at' => 'datetime', 'featured' => 'boolean', 'is_active' => 'boolean'];
    }

    public function app(): BelongsTo
    {
        return $this->belongsTo(HubApp::class, 'hub_app_id');
    }

    public function group(): BelongsTo
    {
        return $this->belongsTo(HubGroup::class, 'hub_group_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function entries(): HasMany
    {
        return $this->hasMany(HubEntry::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(HubReview::class);
    }

    public function savers(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'hub_saved');
    }
}
