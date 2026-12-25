<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** A post, or an answer to one, in the Twitter, Instagram and Reddit mini apps. */
class FeedPost extends Model
{
    public const APPS = ['twitter' => 'Twitter', 'instagram' => 'Instagram', 'reddit' => 'Reddit'];

    protected $fillable = ['app', 'user_id', 'parent_id', 'root_id', 'short_name', 'long_name', 'body', 'image_url', 'is_active'];

    protected $casts = ['is_active' => 'boolean'];

    protected static function booted(): void
    {
        // Written in the admin panel: no account was given.
        static::creating(fn (self $p) => $p->user_id ??= auth()->id());
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function parent(): BelongsTo
    {
        return $this->belongsTo(self::class, 'parent_id');
    }

    public function replies(): HasMany
    {
        return $this->hasMany(self::class, 'parent_id');
    }

    public function marks(): HasMany
    {
        return $this->hasMany(FeedMark::class);
    }
}
