<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SchoolAttendance extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['date' => 'date:Y-m-d', 'is_present' => 'boolean'];
    }

    public function student(): BelongsTo
    {
        return $this->belongsTo(SchoolStudent::class, 'student_id');
    }
}
