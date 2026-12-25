<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SchoolStudent extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['dob' => 'date:Y-m-d', 'admission_date' => 'date:Y-m-d', 'is_active' => 'boolean', 'roll_number' => 'integer'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function schoolClass(): BelongsTo
    {
        return $this->belongsTo(SchoolClass::class, 'class_id');
    }

    public function guardians(): HasMany
    {
        return $this->hasMany(SchoolGuardian::class, 'student_id');
    }

    public function attendances(): HasMany
    {
        return $this->hasMany(SchoolAttendance::class, 'student_id');
    }

    public function submissions(): HasMany
    {
        return $this->hasMany(SchoolSubmission::class, 'student_id');
    }

    public function attempts(): HasMany
    {
        return $this->hasMany(SchoolAttempt::class, 'student_id');
    }

    protected static function booted(): void
    {
        // One by one, so the handed-in files go too.
        static::deleting(fn (self $s) => $s->submissions->each->delete());
        // Electives belong to a class.
        static::updated(fn (self $s) => $s->wasChanged('class_id') && $s->electives()->detach(SchoolClassSubject::where('class_id', '!=', $s->class_id)->pluck('id')));
    }

    /** The elective subjects this student chose. */
    public function electives(): BelongsToMany
    {
        return $this->belongsToMany(SchoolClassSubject::class, 'school_student_subjects', 'student_id', 'class_subject_id');
    }

    /** What the student is taught: the subjects of the class for everybody, and the chosen ones. */
    public function classSubjectIds(): array
    {
        return once(fn () => SchoolClassSubject::where('class_id', $this->class_id)
            ->where(fn ($q) => $q->whereNull('elective_group_id')->orWhereIn('id', $this->electives()->select('school_class_subjects.id')))
            ->pluck('subject_id', 'id')->all());
    }

    public function subjectIds(): array
    {
        return array_values($this->classSubjectIds());
    }

    public function getNameAttribute(): string
    {
        return trim($this->first_name.' '.$this->last_name);
    }
}
