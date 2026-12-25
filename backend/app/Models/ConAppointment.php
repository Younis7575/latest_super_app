<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ConAppointment extends Model
{
    public const NEW = 1;

    public const ACCEPTED = 2;

    public const REJECTED = 3;

    public const COMPLETED = 5;

    /** The app compares these words. */
    public const NAMES = [1 => 'Pending', 2 => 'Accepted', 3 => 'Rejected', 5 => 'Completed'];

    public const FREED = [self::REJECTED];

    protected $guarded = [];

    protected $hidden = ['question'];

    protected function casts(): array
    {
        // The case is unreadable in the database and in the admin panel.
        return ['date' => 'date:Y-m-d', 'fee' => 'float', 'is_paid' => 'boolean', 'question' => 'encrypted'];
    }

    public function customer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'customer_id')->withTrashed();
    }

    public function lawyer(): BelongsTo
    {
        return $this->belongsTo(ConLawyer::class, 'con_lawyer_id');
    }

    /** Who gets the money. */
    public function expert(): User
    {
        return $this->lawyer->user;
    }
}
