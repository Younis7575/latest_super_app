<?php

namespace App\Services;

use App\Models\User;
use App\Models\Wallet;
use App\Models\WalletTransaction;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class WalletService
{
    public function credit(User $user, float $amount, string $reason): WalletTransaction
    {
        return $this->move($user, $amount, true, $reason);
    }

    public function debit(User $user, float $amount, string $reason): WalletTransaction
    {
        return $this->move($user, $amount, false, $reason);
    }

    /** The wallet row is locked so two requests cannot spend the same money. */
    private function move(User $user, float $amount, bool $credit, string $reason): WalletTransaction
    {
        abort_if($amount <= 0, 400, 'Invalid amount');

        return DB::transaction(function () use ($user, $amount, $credit, $reason) {
            $wallet = Wallet::where('user_id', $user->id)->lockForUpdate()->firstOrFail();
            abort_if(! $credit && $wallet->balance < $amount, 400, 'Insufficient wallet balance');
            $wallet->update(['balance' => round($wallet->balance + ($credit ? $amount : -$amount), 2)]);

            return $wallet->transactions()->create([
                'amount' => $amount,
                'is_credit' => $credit,
                'reason' => $reason,
                'ref' => (string) Str::ulid(),
            ]);
        });
    }
}
