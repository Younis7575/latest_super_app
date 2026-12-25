<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SchoolGrade extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['from' => 'integer'];
    }

    public static function for(float $percentage): string
    {
        return once(fn () => self::orderByDesc('from')->get())->first(fn ($g) => $percentage >= $g->from)?->name ?? '';
    }
}
