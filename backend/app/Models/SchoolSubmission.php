<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SchoolSubmission extends Model
{
    use Concerns\HasSchoolFiles;

    protected $guarded = [];

    protected function casts(): array
    {
        return ['status' => 'integer', 'points' => 'integer'];
    }

    public function assignment(): BelongsTo
    {
        return $this->belongsTo(SchoolAssignment::class, 'assignment_id');
    }

    public function student(): BelongsTo
    {
        return $this->belongsTo(SchoolStudent::class, 'student_id');
    }

    public const IN_REVIEW = 0;

    public const ACCEPTED = 1;

    public const REJECTED = 2;

    public const AGAIN = 3;

    public const STATUSES = [0 => 'In review', 1 => 'Accepted', 2 => 'Rejected', 3 => 'Handed in again'];
}
