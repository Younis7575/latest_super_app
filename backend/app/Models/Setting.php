<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Setting extends Model
{
    protected $guarded = [];

    protected static function booted(): void
    {
        static::saved(fn () => cache()->forget('settings'));
        static::deleted(fn () => cache()->forget('settings'));
    }

    public static function get(string $key, mixed $default = null): mixed
    {
        $all = cache()->rememberForever('settings', fn () => static::pluck('value', 'key')->all());

        return $all[$key] ?? $default;
    }
}
