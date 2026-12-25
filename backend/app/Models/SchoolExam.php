<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SchoolExam extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_published' => 'boolean'];
    }

    public function schoolClass(): BelongsTo
    {
        return $this->belongsTo(SchoolClass::class, 'class_id');
    }

    public function year(): BelongsTo
    {
        return $this->belongsTo(SchoolYear::class, 'year_id');
    }

    public function papers(): HasMany
    {
        return $this->hasMany(SchoolExamPaper::class, 'exam_id')->orderBy('date')->orderBy('start_time');
    }
}
