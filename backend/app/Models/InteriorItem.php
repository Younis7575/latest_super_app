<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Everything the Interior Design mini app shows; `kind` says on which tab. */
class InteriorItem extends Model
{
    public const KINDS = [
        'shop' => 'Shop (Home tab)', 'product' => 'Best seller (Home tab)',
        'room' => 'Room (Category tab)', 'room_item' => 'Product in a room',
        'design' => 'Design group (Design tab)', 'design_item' => 'Picture in a design group',
    ];

    /** Kinds that sit under another entry. */
    public const PARENTS = ['room_item' => 'room', 'design_item' => 'design'];

    protected $guarded = [];

    protected function casts(): array
    {
        return ['is_active' => 'boolean', 'price' => 'float'];
    }

    public function parent(): BelongsTo
    {
        return $this->belongsTo(self::class);
    }

    public function children(): HasMany
    {
        return $this->hasMany(self::class, 'parent_id')->where('is_active', true)->orderBy('sort')->orderBy('id');
    }
}
