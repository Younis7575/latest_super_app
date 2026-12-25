<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** One student sitting one online exam. There is never a second one. */
class SchoolAttempt extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['started_at' => 'datetime', 'submitted_at' => 'datetime', 'answers' => 'array', 'marks' => 'integer', 'total_marks' => 'integer'];
    }

    public function onlineExam(): BelongsTo
    {
        return $this->belongsTo(SchoolOnlineExam::class, 'online_exam_id');
    }

    public function student(): BelongsTo
    {
        return $this->belongsTo(SchoolStudent::class, 'student_id');
    }
}
