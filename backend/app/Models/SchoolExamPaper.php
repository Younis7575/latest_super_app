<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SchoolExamPaper extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['date' => 'date:Y-m-d', 'total_marks' => 'integer', 'passing_marks' => 'integer'];
    }

    public function exam(): BelongsTo
    {
        return $this->belongsTo(SchoolExam::class, 'exam_id');
    }

    public function subject(): BelongsTo
    {
        return $this->belongsTo(SchoolSubject::class, 'subject_id');
    }

    public function marks(): HasMany
    {
        return $this->hasMany(SchoolExamMark::class, 'paper_id');
    }
}
