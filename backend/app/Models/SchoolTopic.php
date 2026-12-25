<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SchoolTopic extends Model
{
    use Concerns\HasSchoolFiles;

    protected $guarded = [];

    public function lesson(): BelongsTo
    {
        return $this->belongsTo(SchoolLesson::class, 'lesson_id');
    }
}
