<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SchoolAssignment extends Model
{
    use Concerns\HasSchoolFiles;

    protected $guarded = [];

    protected function casts(): array
    {
        return ['due_at' => 'datetime', 'resubmission' => 'boolean', 'points' => 'integer', 'extra_days' => 'integer'];
    }

    public function schoolClass(): BelongsTo
    {
        return $this->belongsTo(SchoolClass::class, 'class_id');
    }

    public function subject(): BelongsTo
    {
        return $this->belongsTo(SchoolSubject::class, 'subject_id');
    }

    public function submissions(): HasMany
    {
        return $this->hasMany(SchoolSubmission::class, 'assignment_id');
    }

    protected static function booted(): void
    {
        static::deleting(fn (self $a) => $a->submissions->each->delete());
    }
}
