<?php

namespace App\Models\Concerns;

use Illuminate\Support\Str;

/** Makes a unique slug from the title or name when none is given. */
trait FillsSlug
{
    protected static function bootFillsSlug(): void
    {
        static::creating(function ($m) {
            if (filled($m->slug)) {
                return;
            }
            $slug = Str::limit(Str::slug($m->title ?? $m->name), 200, '') ?: Str::lower(Str::random(8));
            $m->slug = static::where('slug', $slug)->exists() ? $slug.'-'.Str::lower(Str::random(6)) : $slug;
        });
    }
}
