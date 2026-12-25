<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SchoolYear extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['start_date' => 'date:Y-m-d', 'end_date' => 'date:Y-m-d', 'is_current' => 'boolean'];
    }

    protected static function booted(): void
    {
        // Only one year is the current one.
        static::saved(fn (self $y) => $y->is_current && self::whereKeyNot($y->id)->update(['is_current' => false]));
    }

    public static function current(): ?self
    {
        return self::orderByDesc('is_current')->orderByDesc('start_date')->first();
    }
}
