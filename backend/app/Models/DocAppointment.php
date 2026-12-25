<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DocAppointment extends Model
{
    public const ABSENT = 0;

    public const NEW = 1;

    public const ACCEPTED = 3;

    public const COMPLETED = 4;

    public const CANCELLED = 5;

    public const NAMES = [0 => 'Absent', 1 => 'New', 3 => 'Accepted', 4 => 'Completed', 5 => 'Cancelled'];

    /** The time is free again. */
    public const FREED = [self::ABSENT, self::CANCELLED];

    protected $guarded = [];

    protected $hidden = ['description', 'prescription'];

    protected function casts(): array
    {
        // The health note is unreadable in the database and in the admin panel.
        return ['date' => 'date:Y-m-d', 'fee' => 'float', 'is_paid' => 'boolean', 'description' => 'encrypted'];
    }

    /** Online bookings count once they are paid. */
    public function scopeConfirmed(Builder $q): void
    {
        $q->where(fn ($w) => $w->where('payment_type', 'COD')->orWhere('is_paid', true));
    }

    public function customer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'customer_id')->withTrashed();
    }

    public function doctor(): BelongsTo
    {
        return $this->belongsTo(DocDoctor::class, 'doc_doctor_id');
    }

    /** Who gets the money. */
    public function expert(): User
    {
        return $this->doctor->user;
    }
}
