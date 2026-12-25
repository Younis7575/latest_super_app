<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class HubApp extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['dark' => 'boolean', 'config' => 'array', 'fields' => 'array'];
    }

    public function vendorType(): BelongsTo
    {
        return $this->belongsTo(VendorType::class);
    }

    public function groups(): HasMany
    {
        return $this->hasMany(HubGroup::class);
    }

    public function items(): HasMany
    {
        return $this->hasMany(HubItem::class);
    }

    public function members(): HasMany
    {
        return $this->hasMany(HubMember::class);
    }

    public function entries(): HasMany
    {
        return $this->hasMany(HubEntry::class);
    }

    public function rule(string $key, mixed $default = null): mixed
    {
        return $this->config[$key] ?? $default;
    }

    /** What the kind allows: partner, anyone, personal. */
    public function allows(string $what): bool
    {
        return (bool) config("hub.kinds.{$this->kind}.{$what}", false);
    }
}
