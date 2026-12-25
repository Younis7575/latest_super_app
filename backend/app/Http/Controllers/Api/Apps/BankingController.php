<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Api\ApiController;
use App\Models\BankingRequest;
use App\Models\WalletTransaction;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

/** Mobile banking: a view on the wallet every other mini app uses too. */
class BankingController extends ApiController
{
    private const LIMIT = 50;

    /**
     * Wallet transfers of the signed-in user. The wallet writes two entries for each one
     * ("Transfer to <name>" and "Transfer from <name>"); the app wants both people in one row.
     */
    public function transfers(Request $r)
    {
        $me = $r->user();
        $list = $me->wallet->transactions()->where(fn ($q) => $q->where('reason', 'like', 'Transfer to %')->orWhere('reason', 'like', 'Transfer from %'))
            ->latest('id')->limit(self::LIMIT)->get();
        $sent = $list->where('is_credit', false);
        $pairs = $sent->isEmpty() ? collect() : WalletTransaction::with('wallet.user')->where('is_credit', true)->where('reason', "Transfer from {$me->name}")
            ->where('wallet_id', '!=', $me->wallet->id)->where('id', '>', $sent->min('id'))->orderBy('id')->get();

        return ['data' => $list->map(function ($t) use ($me, $pairs) {
            $mine = $this->person($me->id, $me->name);
            $name = Str::after($t->reason, $t->is_credit ? 'Transfer from ' : 'Transfer to ');
            $to = $t->is_credit ? null : $pairs->first(fn ($p) => $p->id > $t->id && $p->amount === $t->amount && $p->wallet->user?->name === $name)?->wallet->user;
            $other = $this->person($to?->id, $name);
            $amount = number_format($t->amount, 2, '.', '');

            return [
                'id' => $t->id,
                // Text on purpose: one of the two screens parses these as String.
                'sender_id' => $t->is_credit ? '' : (string) $me->id,
                'reciver_id' => (string) ($t->is_credit ? $me->id : $to?->id),
                'is_credit' => $t->is_credit ? $amount : '0.00',
                'is_debit' => $t->is_credit ? '0.00' : $amount,
                'status' => ucfirst($t->status),
                'usersender' => [$t->is_credit ? $other : $mine],
                'usersreciver' => [$t->is_credit ? $mine : $other],
            ] + $this->times($t);
        })->values()];
    }

    /** Deposits or withdrawals; the route says which. */
    public function requests(Request $r, string $any, string $type)
    {
        return ['data' => BankingRequest::where('user_id', $r->user()->id)->where('type', $type)->latest('id')->limit(self::LIMIT)->get()->map(fn ($q) => $this->present($q))];
    }

    public function store(Request $r, string $type)
    {
        $d = $r->validate([
            'amount' => 'required|numeric|min:1|max:1000000',
            'payment_method' => 'required|string|max:100',
            'account' => ($type === 'withdrawal' ? 'required' : 'nullable').'|string|max:255',
        ]);

        return $this->ok('Request sent', ['data' => $this->present(BankingRequest::open($r->user(), $type, (float) $d['amount'], $d['payment_method'], $d['account'] ?? null))]);
    }

    private function present(BankingRequest $q): array
    {
        $amount = number_format($q->amount, 2, '.', '');

        return [
            'id' => $q->id, 'user_id' => $q->user_id, 'payment_method' => $q->payment_method,
            'amount' => $amount, 'final_amount' => $amount, 'final_amo' => $amount, 'status' => ucfirst($q->status),
            // The app declares these three as Null: any text here empties its list.
            'withdraw_information' => null, 'admin_feedback' => null, 'deleted_at' => null,
        ] + $this->times($q);
    }

    /** Only a name: the other person's phone and email are not ours to show. */
    private function person(?int $id, string $name): array
    {
        return ['id' => $id, 'name' => $name, 'language' => 'en', 'created_at' => '', 'updated_at' => '', 'roles' => [], 'media' => []];
    }

    private function times($m): array
    {
        return ['created_at' => $m->created_at->format('Y-m-d H:i:s'), 'updated_at' => $m->updated_at->format('Y-m-d H:i:s')];
    }
}
