<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class StreamSeason extends Model
{
    protected $guarded = [];

    public function episodes(): HasMany
    {
        return $this->hasMany(StreamEpisode::class)->orderBy('episode_number');
    }
}
