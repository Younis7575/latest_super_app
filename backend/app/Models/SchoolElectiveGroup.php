<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SchoolElectiveGroup extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['selectable' => 'integer'];
    }

    public function schoolClass(): BelongsTo
    {
        return $this->belongsTo(SchoolClass::class, 'class_id');
    }

    public function classSubjects(): HasMany
    {
        return $this->hasMany(SchoolClassSubject::class, 'elective_group_id');
    }
}
