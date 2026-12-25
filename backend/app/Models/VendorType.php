<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class VendorType extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'has_banners' => 'boolean',
            'is_active' => 'boolean',
        ];
    }

    /** Set for the apps that run on the hub tables (40 and up). */
    public function hub(): HasOne
    {
        return $this->hasOne(HubApp::class);
    }

    public function categories(): HasMany
    {
        return $this->hasMany(Category::class);
    }

    public function banners(): HasMany
    {
        return $this->hasMany(Banner::class);
    }

    public function vendors(): HasMany
    {
        return $this->hasMany(Vendor::class);
    }
}
