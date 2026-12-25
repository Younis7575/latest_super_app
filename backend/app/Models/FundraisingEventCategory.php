<?php

namespace App\Models;

use App\Models\Concerns\FillsSlug;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class FundraisingEventCategory extends Model
{
    use FillsSlug;

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }

    public function events(): HasMany
    {
        return $this->hasMany(FundraisingEvent::class);
    }
}
