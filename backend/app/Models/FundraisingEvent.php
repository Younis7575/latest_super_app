<?php

namespace App\Models;

use App\Models\Concerns\FillsSlug;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FundraisingEvent extends Model
{
    use FillsSlug;

    protected $guarded = [];

    protected function casts(): array
    {
        return ['starts_at' => 'datetime', 'is_active' => 'boolean'];
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(FundraisingEventCategory::class, 'fundraising_event_category_id');
    }
}
