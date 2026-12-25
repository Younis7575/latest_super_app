<?php

namespace App\Models;

use App\Models\Concerns\FillsSlug;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class FundraisingCampaign extends Model
{
    use FillsSlug;

    protected $guarded = [];

    protected function casts(): array
    {
        return ['goal' => 'float', 'is_active' => 'boolean'];
    }

    public function donations(): HasMany
    {
        return $this->hasMany(FundraisingDonation::class);
    }
}
