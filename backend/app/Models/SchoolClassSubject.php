<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** A subject a class has: for everybody, or to choose from an elective group. */
class SchoolClassSubject extends Model
{
    protected $guarded = [];

    public function schoolClass(): BelongsTo
    {
        return $this->belongsTo(SchoolClass::class, 'class_id');
    }

    public function subject(): BelongsTo
    {
        return $this->belongsTo(SchoolSubject::class, 'subject_id');
    }

    public function teacher(): BelongsTo
    {
        return $this->belongsTo(SchoolTeacher::class, 'teacher_id');
    }

    public function electiveGroup(): BelongsTo
    {
        return $this->belongsTo(SchoolElectiveGroup::class, 'elective_group_id');
    }
}
