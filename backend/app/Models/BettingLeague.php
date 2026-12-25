<?php

namespace App\Models;

use App\Models\Concerns\FillsSlug;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BettingLeague extends Model
{
    use FillsSlug;

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(BettingCategory::class, 'betting_category_id');
    }

    public function matches(): HasMany
    {
        return $this->hasMany(BettingMatch::class);
    }
}
