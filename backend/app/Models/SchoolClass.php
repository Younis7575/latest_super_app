<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SchoolClass extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_open' => 'boolean'];
    }

    public function classSubjects(): HasMany
    {
        return $this->hasMany(SchoolClassSubject::class, 'class_id');
    }

    public function electiveGroups(): HasMany
    {
        return $this->hasMany(SchoolElectiveGroup::class, 'class_id')->orderBy('id');
    }

    public function students(): HasMany
    {
        return $this->hasMany(SchoolStudent::class, 'class_id');
    }

    public function slots(): HasMany
    {
        return $this->hasMany(SchoolSlot::class, 'class_id');
    }

    protected static function booted(): void
    {
        // New students go to one class, so opening one closes the others.
        static::saved(fn (self $c) => $c->is_open && self::whereKeyNot($c->id)->update(['is_open' => false]));
    }

    public function getTitleAttribute(): string
    {
        return trim($this->name.' '.$this->section);
    }
}
