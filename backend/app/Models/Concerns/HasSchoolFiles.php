<?php

namespace App\Models\Concerns;

use App\Models\SchoolFile;
use Illuminate\Database\Eloquent\Relations\MorphMany;

trait HasSchoolFiles
{
    protected static function bootHasSchoolFiles(): void
    {
        static::deleting(fn (self $m) => $m->files->each->delete());
    }

    public function files(): MorphMany
    {
        return $this->morphMany(SchoolFile::class, 'owner')->orderBy('id');
    }
}
