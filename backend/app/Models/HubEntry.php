<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class HubEntry extends Model
{
    protected $guarded = [];

    /** Statuses that no longer hold a seat, room or slot. */
    public const FREED = ['cancelled', 'rejected', 'outbid'];

    public const STATUSES = ['pending' => 'New', 'confirmed' => 'Confirmed', 'active' => 'In progress', 'done' => 'Done', 'cancelled' => 'Cancelled', 'rejected' => 'Rejected', 'outbid' => 'Outbid'];

    protected function casts(): array
    {
        return ['data' => 'array', 'amount' => 'float', 'paid' => 'boolean', 'starts_at' => 'datetime', 'ends_at' => 'datetime'];
    }

    public function app(): BelongsTo
    {
        return $this->belongsTo(HubApp::class, 'hub_app_id');
    }

    public function item(): BelongsTo
    {
        return $this->belongsTo(HubItem::class, 'hub_item_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function owner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'owner_id');
    }
}
