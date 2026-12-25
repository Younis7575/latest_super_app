<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SchoolLesson extends Model
{
    use Concerns\HasSchoolFiles;

    protected $guarded = [];

    public function schoolClass(): BelongsTo
    {
        return $this->belongsTo(SchoolClass::class, 'class_id');
    }

    public function subject(): BelongsTo
    {
        return $this->belongsTo(SchoolSubject::class, 'subject_id');
    }

    public function topics(): HasMany
    {
        return $this->hasMany(SchoolTopic::class, 'lesson_id')->orderBy('sort')->orderBy('id');
    }

    protected static function booted(): void
    {
        // One by one, so the topics' files go too.
        static::deleting(fn (self $l) => $l->topics->each->delete());
    }
}
