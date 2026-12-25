<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

/** A row on the Music home screen. */
class MusicSection extends Model
{
    public const LAYOUTS = ['list_view' => 'List', 'square' => 'Square covers'];

    protected $fillable = ['title', 'short_title', 'layout', 'sort', 'is_active'];

    protected $casts = ['is_active' => 'boolean'];

    public function songs(): BelongsToMany
    {
        return $this->belongsToMany(MusicSong::class, 'music_section_song');
    }
}
