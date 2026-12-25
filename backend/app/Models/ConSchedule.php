<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ConSchedule extends Model
{
    public const TYPES = [1 => 'Video Call', 2 => 'Audio Call', 3 => 'Online Chat'];

    public const CHAT = 3;

    public const DAYS = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];

    protected $guarded = [];

    protected function casts(): array
    {
        return ['fee' => 'float'];
    }
}
