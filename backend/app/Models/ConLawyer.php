<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Str;

/** The public page of a user whose type is "lawyer". */
class ConLawyer extends Model
{
    protected $guarded = [];

    protected static function booted(): void
    {
        static::creating(function (ConLawyer $l) {
            $l->first_name ??= Str::before($l->user->name, ' ');
            $l->last_name ??= trim(Str::after($l->user->name.' ', ' '));
            $l->user_name ??= Str::limit(Str::slug($l->user->name) ?: 'lawyer', 60, '').'-'.$l->user_id;
        });
    }

    protected function casts(): array
    {
        return ['is_featured' => 'boolean', 'is_active' => 'boolean'];
    }

    public static function for(User $user): self
    {
        return self::where('user_id', $user->id)->first() ?? self::createOrFirst(['user_id' => $user->id])->refresh();
    }

    public function scopeOpen(Builder $q): void
    {
        $q->where('con_lawyers.is_active', true)->whereHas('user', fn ($u) => $u->whereNull('deleted_at')->where('is_active', true)->where('type', 'lawyer'));
    }

    public function name(): string
    {
        return trim($this->first_name.' '.$this->last_name);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    public function firm(): BelongsTo
    {
        return $this->belongsTo(ConFirm::class, 'con_firm_id');
    }

    public function categories(): BelongsToMany
    {
        return $this->belongsToMany(ConCategory::class, 'con_category_lawyer');
    }

    public function schedules(): HasMany
    {
        return $this->hasMany(ConSchedule::class)->orderBy('type')->orderBy('day')->orderBy('start_time');
    }

    public function appointments(): HasMany
    {
        return $this->hasMany(ConAppointment::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(ConReview::class);
    }
}
