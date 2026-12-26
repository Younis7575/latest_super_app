<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Written with the contact form of the app or the website, read in the admin panel. */
class ContactMessage extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['handled' => 'boolean'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }
}
