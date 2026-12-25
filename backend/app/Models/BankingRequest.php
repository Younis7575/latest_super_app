<?php

namespace App\Models;

use App\Services\WalletService;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\DB;

/** A customer asks to put money into the wallet or take it out; an admin decides once. */
class BankingRequest extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['amount' => 'float', 'reviewed_at' => 'datetime'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    /** Withdrawal money leaves the wallet now, so it cannot be spent while the request waits. */
    public static function open(User $user, string $type, float $amount, string $method, ?string $account): self
    {
        return DB::transaction(function () use ($user, $type, $amount, $method, $account) {
            $amount = round($amount, 2);
            if ($type === 'withdrawal') {
                app(WalletService::class)->debit($user, $amount, 'Withdrawal request');
            }

            return self::create(['user_id' => $user->id, 'type' => $type, 'amount' => $amount, 'payment_method' => $method, 'account' => $account, 'status' => 'pending']);
        });
    }

    /** The row is locked, so two clicks (or two admins) cannot pay the same request twice. */
    public function review(bool $approve, ?User $admin = null, ?string $note = null): self
    {
        return DB::transaction(function () use ($approve, $admin, $note) {
            $q = self::lockForUpdate()->findOrFail($this->id);
            abort_if($q->status !== 'pending', 400, 'This request was already handled');
            if ($approve && $q->type === 'deposit') {
                app(WalletService::class)->credit($q->user, $q->amount, 'Deposit approved');
            }
            if (! $approve && $q->type === 'withdrawal') {
                app(WalletService::class)->credit($q->user, $q->amount, 'Withdrawal rejected, money returned');
            }
            $q->update(['status' => $approve ? 'approved' : 'rejected', 'note' => $note, 'reviewed_by' => $admin?->id, 'reviewed_at' => now()]);

            return $q;
        });
    }
}
