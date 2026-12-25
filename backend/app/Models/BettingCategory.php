<?php

namespace App\Models;

use App\Models\Concerns\FillsSlug;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BettingCategory extends Model
{
    use FillsSlug;

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }

    public function leagues(): HasMany
    {
        return $this->hasMany(BettingLeague::class);
    }
}
