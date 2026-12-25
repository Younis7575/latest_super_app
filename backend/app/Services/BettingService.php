<?php

namespace App\Services;

use App\Models\BettingBet;
use App\Models\BettingMatch;
use App\Models\BettingOption;
use App\Models\BettingQuestion;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * Every change of a question or its bets first locks the question row.
 * So no bet slips in while a result is being paid, and a result is paid once.
 */
class BettingService
{
    public function __construct(private WalletService $wallet) {}

    public function place(User $user, int $matchId, int $optionId, float $stake): BettingBet
    {
        // Looked up before the transaction: the lock must be its first read, or the sums below could be out of date.
        $questionId = BettingOption::whereKey($optionId)->value('betting_question_id');

        return DB::transaction(function () use ($user, $matchId, $optionId, $questionId, $stake) {
            $question = BettingQuestion::lockForUpdate()->find($questionId);
            abort_if(! $question || $question->betting_match_id !== $matchId, 404, 'This option does not belong to this match');
            abort_if($question->status !== BettingQuestion::OPEN || ! BettingMatch::open()->whereKey($matchId)->exists(), 400, 'Betting on this match is closed');
            $option = $question->options()->where('is_active', true)->find($optionId);
            abort_unless((bool) $option, 400, 'This option is not available any more');

            abort_if($stake < $option->min_stake, 400, 'The minimum stake is '.number_format($option->min_stake, 2));
            $already = (float) $option->bets()->where('user_id', $user->id)->sum('stake');
            abort_if(round($already + $stake, 2) > $option->max_stake, 400, 'The maximum stake on this option is '.number_format($option->max_stake, 2));

            $this->wallet->debit($user, $stake, $this->reason('Bet', $question));

            return BettingBet::create([
                'user_id' => $user->id, 'betting_match_id' => $matchId, 'betting_question_id' => $question->id, 'betting_option_id' => $option->id,
                'stake' => $stake, 'ratio' => $option->ratio, 'payout' => round($stake * $option->ratio, 2),
                'balance_after' => $user->wallet()->value('balance'), 'status' => BettingBet::PENDING,
            ]);
        });
    }

    /** Pays the winners. Returns false when the result was already in. */
    public function settle(BettingQuestion $question, int $winningOptionId): bool
    {
        return $this->finish($question, function (BettingQuestion $q) use ($winningOptionId) {
            abort_unless($q->options()->whereKey($winningOptionId)->exists(), 422, 'This option does not belong to this question');
            foreach ($this->pending($q) as $bet) {
                $won = $bet->betting_option_id === $winningOptionId;
                if ($won) {
                    $this->wallet->credit($bet->user, $bet->payout, $this->reason('Bet won', $q));
                }
                $bet->update(['status' => $won ? BettingBet::WON : BettingBet::LOST, 'settled_at' => now()]);
            }
            $q->update(['status' => BettingQuestion::SETTLED, 'winning_option_id' => $winningOptionId, 'settled_at' => now()]);
        });
    }

    /** Gives every stake back. Returns false when the result was already in. */
    public function cancel(BettingQuestion $question): bool
    {
        return $this->finish($question, function (BettingQuestion $q) {
            foreach ($this->pending($q) as $bet) {
                $this->wallet->credit($bet->user, $bet->stake, $this->reason('Bet refunded', $q));
                $bet->update(['status' => BettingBet::REFUNDED, 'settled_at' => now()]);
            }
            $q->update(['status' => BettingQuestion::CANCELLED, 'settled_at' => now()]);
        });
    }

    /** Stop or allow new bets. Does nothing once the result is in. */
    public function setOpen(BettingQuestion $question, bool $open): bool
    {
        return $this->finish($question, fn (BettingQuestion $q) => $q->update(['status' => $open ? BettingQuestion::OPEN : BettingQuestion::CLOSED]));
    }

    /** Calls the match off: questions without a result are cancelled and their bets refunded. */
    public function cancelMatch(BettingMatch $match): int
    {
        return DB::transaction(function () use ($match) {
            $count = $match->questions()->orderBy('id')->get()->filter(fn ($q) => $this->cancel($q))->count();
            $match->update(['is_active' => false]);

            return $count;
        });
    }

    private function finish(BettingQuestion $question, callable $work): bool
    {
        return DB::transaction(function () use ($question, $work) {
            $q = BettingQuestion::with('match')->lockForUpdate()->findOrFail($question->id);
            if ($q->isFinal()) {
                return false;
            }
            $work($q);

            return true;
        });
    }

    private function pending(BettingQuestion $q)
    {
        return $q->bets()->where('status', BettingBet::PENDING)->with('user')->orderBy('id')->lockForUpdate()->get();
    }

    private function reason(string $what, BettingQuestion $q): string
    {
        return Str::limit("{$what}: {$q->match->title}", 200);
    }
}
