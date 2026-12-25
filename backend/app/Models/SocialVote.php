<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SocialVote extends Model
{
    protected $guarded = [];

    public $timestamps = false;

    protected function casts(): array
    {
        return ['hot' => 'boolean'];
    }
}
