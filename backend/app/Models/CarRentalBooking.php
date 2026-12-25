<?php

namespace App\Models;

use App\Services\WalletService;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\DB;

/** Pending -> Pick_up -> Drop -> Completed, or Pending -> Cancelled. */
class CarRentalBooking extends Model
{
    protected $table = 'carrental_bookings';

    public const OPEN = ['Pending', 'Pick_up', 'Drop'];

    public const CLOSED = ['Completed', 'Cancelled'];

    protected $guarded = [];

    protected $hidden = ['pickup_otp', 'drop_otp'];

    protected function casts(): array
    {
        return [
            'pickup_at' => 'datetime', 'return_at' => 'datetime', 'pickup_verified_at' => 'datetime', 'drop_verified_at' => 'datetime', 'reviewed_at' => 'datetime',
            'with_driver' => 'boolean', 'per_hour' => 'boolean', 'interior_photos' => 'array', 'exterior_photos' => 'array',
            'price' => 'float', 'subtotal' => 'float', 'tax' => 'float', 'discount' => 'float', 'wallet_amount' => 'float', 'due_amount' => 'float',
        ];
    }

    public function car(): BelongsTo
    {
        return $this->belongsTo(CarRentalCar::class, 'car_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    /** Bookings that keep the car busy at any moment between the two times. */
    public function scopeBusy(Builder $q, $from, $to): void
    {
        $q->whereIn('status', ['Pending', 'Pick_up'])->where('pickup_at', '<', $to)->where('return_at', '>', $from);
    }

    /** One step forward. The row is locked, so a double tap counts once. */
    public function advance(string $from, string $to, array $data = []): void
    {
        DB::transaction(function () use ($from, $to, $data) {
            $b = self::lockForUpdate()->findOrFail($this->id);
            abort_if($b->status !== $from, 400, 'This booking can not be changed any more');
            $b->update(['status' => $to] + $data);
        });
        $this->refresh();
    }

    /** Only before pick-up. Money from the wallet goes back to the wallet. */
    public function cancel(string $reason): void
    {
        DB::transaction(function () use ($reason) {
            $this->advance('Pending', 'Cancelled', ['cancel_reason' => $reason]);
            if ($this->wallet_amount > 0) {
                app(WalletService::class)->credit($this->user, $this->wallet_amount, "Refund for car booking #{$this->id}");
            }
        });
    }

    /** Wallet money of an owner's completed bookings, less what they already asked for. Cash was paid to them directly. */
    public static function earningsOf(User $owner): float
    {
        $in = self::where('status', 'Completed')->whereHas('car', fn ($q) => $q->where('owner_id', $owner->id))->sum('wallet_amount');
        $out = CarRentalPayout::where('user_id', $owner->id)->where('status', '!=', 'rejected')->sum('amount');

        return round($in - $out, 2);
    }
}
