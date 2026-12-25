<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MusicSong extends Model
{
    protected $fillable = ['title', 'artist', 'description', 'image', 'audio', 'is_active'];

    protected $casts = ['is_active' => 'boolean'];
}
