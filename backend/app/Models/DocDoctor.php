<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** The public page of a user whose type is "doctor". */
class DocDoctor extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['lat' => 'float', 'lon' => 'float', 'fee' => 'float', 'is_active' => 'boolean'];
    }

    /** A new doctor has no page yet: the app needs one with a speciality to open at all. */
    public static function for(User $user): self
    {
        return self::where('user_id', $user->id)->first() ?? self::createOrFirst(['user_id' => $user->id], [
            'doc_speciality_id' => (DocSpeciality::orderBy('id')->first() ?? DocSpeciality::create(['name' => 'General']))->id,
        ])->refresh();
    }

    /** Doctors a customer may see: the account is approved and the page is on. */
    public function scopeOpen(Builder $q): void
    {
        $q->where('doc_doctors.is_active', true)->whereHas('user', fn ($u) => $u->whereNull('deleted_at')->where('is_active', true)->where('type', 'doctor'));
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    public function speciality(): BelongsTo
    {
        return $this->belongsTo(DocSpeciality::class, 'doc_speciality_id');
    }

    public function schedules(): HasMany
    {
        return $this->hasMany(DocSchedule::class)->orderBy('day')->orderBy('start_time');
    }

    public function holidays(): HasMany
    {
        return $this->hasMany(DocHoliday::class)->orderBy('start_date');
    }

    public function appointments(): HasMany
    {
        return $this->hasMany(DocAppointment::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(DocReview::class);
    }

    public function onHoliday(string $date): bool
    {
        return $this->holidays()->where('start_date', '<=', $date)->where('end_date', '>=', $date)->exists();
    }

    public function photo(): ?string
    {
        return $this->image ?: $this->user?->photo;
    }
}
