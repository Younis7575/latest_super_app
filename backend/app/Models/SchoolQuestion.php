<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SchoolQuestion extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_math' => 'boolean', 'marks' => 'integer'];
    }

    public function onlineExam(): BelongsTo
    {
        return $this->belongsTo(SchoolOnlineExam::class, 'online_exam_id');
    }

    public function options(): HasMany
    {
        return $this->hasMany(SchoolOption::class, 'question_id')->orderBy('id');
    }
}
