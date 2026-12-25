<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class ConCategory extends Model
{
    protected $guarded = [];

    public function main(): BelongsTo
    {
        return $this->belongsTo(ConMainCategory::class, 'con_main_category_id');
    }

    public function lawyers(): BelongsToMany
    {
        return $this->belongsToMany(ConLawyer::class, 'con_category_lawyer');
    }
}
