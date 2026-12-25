<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SchoolExamMark extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['marks' => 'integer'];
    }

    public function paper(): BelongsTo
    {
        return $this->belongsTo(SchoolExamPaper::class, 'paper_id');
    }

    public function student(): BelongsTo
    {
        return $this->belongsTo(SchoolStudent::class, 'student_id');
    }
}
