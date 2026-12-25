<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

/** A message to everyone, shown behind the bell. */
class FitnessNotice extends Model
{
    protected $guarded = [];

    public function readers(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'fitness_notice_reads')->withPivot('read_at');
    }
}
