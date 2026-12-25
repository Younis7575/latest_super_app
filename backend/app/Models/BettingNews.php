<?php

namespace App\Models;

use App\Models\Concerns\FillsSlug;
use Illuminate\Database\Eloquent\Model;

class BettingNews extends Model
{
    use FillsSlug;

    protected $table = 'betting_news';

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean'];
    }
}
