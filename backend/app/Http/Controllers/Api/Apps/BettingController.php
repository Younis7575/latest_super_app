<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Api\ApiController;
use App\Models\BettingBanner;
use App\Models\BettingBet;
use App\Models\BettingCategory;
use App\Models\BettingLeague;
use App\Models\BettingMatch;
use App\Models\BettingNews;
use App\Models\BettingOption;
use App\Models\BettingQuestion;
use App\Services\BettingService;
use App\Support\Present;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;

/** Sports betting with the wallet. The stake comes from the app; odds, limits and winnings never do. */
class BettingController extends ApiController
{
    public function home()
    {
        [$later, $live] = $this->matches()->partition(fn ($m) => $m->starts_at->isFuture());

        return [
            'page_title' => 'Home', 'success' => true,
            'slider' => BettingBanner::where('is_active', true)->latest('id')->limit(10)->get()->map(fn ($b) => [
                'id' => $b->id, 'title' => $b->title,
                // The app puts {site}/public/upload/banner/ in front; this leads back to the site's root.
                'image' => "../../../storage/{$b->image}", 'image_url' => Present::image($b->image),
            ] + $this->dates($b)),
            'news' => $this->newsList(),
            'category' => BettingCategory::where('is_active', true)->orderBy('id')->get()->map($this->presentCategory(...)),
            'sub_category' => BettingLeague::where('is_active', true)->with('category')->orderBy('id')->get()->map(fn ($l) => $this->league($l) + ['cat' => $this->presentCategory($l->category)]),
            'matches' => $live->map($this->match(...))->values(),
            'up_com_matche' => $later->map($this->match(...))->values(),
            // The app has no screen for these, and other people's bets are private.
            'weeklyLeader' => [], 'leader' => [],
        ];
    }

    public function category(string $slug)
    {
        $c = BettingCategory::where('is_active', true)->where('slug', $slug)->firstOrFail();

        return ['page_title' => $c->name, 'success' => true, 'matches' => $this->matches($c->id)->map($this->match(...)), 'users' => 0, 'totalPrediction' => 0];
    }

    public function news()
    {
        return ['page_title' => 'News', 'success' => true, 'news' => $this->newsList(), 'social' => []];
    }

    public function profile(Request $r)
    {
        return ['page_title' => 'Profile', 'success' => true, 'user' => Present::user($r->user())];
    }

    public function place(Request $r, BettingService $betting)
    {
        // return_amount and betquestion_id are sent too. The app always names the first question, so the option decides.
        $d = $r->validate(['invest_amount' => 'required|numeric|decimal:0,2|min:0.01|max:1000000', 'betoption_id' => 'required|integer', 'match_id' => 'required|integer'], [], ['invest_amount' => 'stake']);
        $bet = $betting->place($r->user(), (int) $d['match_id'], (int) $d['betoption_id'], (float) $d['invest_amount']);

        return ['success' => true, 'message' => 'Your bet has been placed', 'log' => $this->bet($bet->load(['match.league', 'question', 'option']))];
    }

    public function bets(Request $r)
    {
        $list = BettingBet::where('user_id', $r->user()->id)->with(['match.league', 'question', 'option'])->latest('id')->limit(200)->get();

        return ['page_title' => 'My bets', 'success' => true, 'logs' => $list->map($this->bet(...))];
    }

    private function matches(?int $category = null): Collection
    {
        return BettingMatch::open()
            ->when($category, fn ($q) => $q->whereHas('league', fn ($l) => $l->where('betting_category_id', $category)))
            ->with(['league.category', 'questions' => fn ($q) => $q->where('status', BettingQuestion::OPEN)->whereHas('options', fn ($o) => $o->where('is_active', true))->orderBy('id'), 'questions.options' => fn ($q) => $q->where('is_active', true)->orderBy('id')])
            ->orderBy('starts_at')->limit(200)->get();
    }

    private function match(BettingMatch $m): array
    {
        $first = $m->questions->first();

        return $this->matchCore($m) + [
            'image_url_team_1' => Present::image($m->team_1_image), 'image_url_team_2' => Present::image($m->team_2_image),
            'cat' => $this->presentCategory($m->league->category), 'event' => $this->league($m->league),
            'questions' => $m->questions->map(fn ($q) => $this->question($q->setRelation('match', $m))),
            // The app shows all options in one list without the questions, so the later ones carry their question in the name.
            'options' => $m->questions->flatMap(fn ($q) => $q->options->map(
                fn ($o) => ['option_name' => $q->is($first) ? $o->name : "{$q->question}: {$o->name}"] + $this->option($o, $m->id)
            ))->values(),
        ];
    }

    private function matchCore(BettingMatch $m): array
    {
        return [
            'id' => $m->id, 'cat_id' => $m->league->betting_category_id, 'event_id' => $m->betting_league_id,
            'team_1' => $m->team_1, 'team_2' => $m->team_2, 'team_1_image' => (string) $m->team_1_image, 'team_2_image' => (string) $m->team_2_image,
            'team_1_slug' => str($m->team_1)->slug()->value(), 'team_2_slug' => str($m->team_2)->slug()->value(),
            'start_date' => $m->starts_at->toISOString(), 'end_date' => $m->ends_at->toISOString(),
            // 0 is the "Live Now" tab, 1 is "Upcoming".
            'status' => $m->starts_at->isFuture() ? 1 : 0,
        ] + $this->dates($m);
    }

    private function question(BettingQuestion $q): array
    {
        return [
            'id' => $q->id, 'match_id' => $q->betting_match_id, 'question' => $q->question, 'result' => $q->winning_option_id, 'limit' => 0,
            'end_time' => $q->match->ends_at->toISOString(), 'status' => $q->isFinal() ? 1 : 0,
        ] + $this->dates($q);
    }

    private function option(BettingOption $o, int $match): array
    {
        return [
            'id' => $o->id, 'question_id' => $o->betting_question_id, 'match_id' => $match, 'option_name' => $o->name,
            'invest_amount' => '1.00', 'return_amount' => $this->money($o->ratio), 'min_amo' => $this->money($o->min_stake),
            'ratio1' => '1', 'ratio2' => $this->money($o->ratio), 'bet_limit' => $this->money($o->max_stake), 'status' => 1,
        ] + $this->dates($o);
    }

    private function bet(BettingBet $b): array
    {
        return [
            'id' => $b->id, 'user_id' => $b->user_id, 'match_id' => $b->betting_match_id, 'betquestion_id' => $b->betting_question_id, 'betoption_id' => $b->betting_option_id,
            'invest_amount' => $this->money($b->stake),
            'return_amount' => $this->money(match ($b->status) {
                BettingBet::LOST => 0, BettingBet::REFUNDED => $b->stake, default => $b->payout,
            }),
            'charge' => '0', 'remaining_balance' => $this->money($b->balance_after), 'ratio' => $this->money($b->ratio), 'status' => $b->status,
            'image_url_team_1' => Present::image($b->match->team_1_image), 'image_url_team_2' => Present::image($b->match->team_2_image),
            'match' => $this->matchCore($b->match), 'ques' => $this->question($b->question->setRelation('match', $b->match)), 'betoption' => $this->option($b->option, $b->betting_match_id),
        ] + $this->dates($b);
    }

    private function presentCategory(BettingCategory $c): array
    {
        return ['id' => $c->id, 'name' => $c->name, 'slug' => $c->slug, 'status' => 1, 'icon' => ''] + $this->dates($c);
    }

    private function league(BettingLeague $l): array
    {
        return ['id' => $l->id, 'cat_id' => $l->betting_category_id, 'name' => $l->name, 'slug' => $l->slug, 'status' => 1, 'key' => $l->slug] + $this->dates($l);
    }

    private function newsList(): Collection
    {
        return BettingNews::where('is_active', true)->latest('id')->limit(50)->get()->map(fn ($n) => [
            'id' => $n->id, 'title' => $n->title, 'slug' => $n->slug, 'description' => $n->description, 'blog_cat_id' => 0,
            'image' => (string) $n->image, 'image_url' => Present::image($n->image),
        ] + $this->dates($n));
    }

    private function dates(Model $m): array
    {
        return ['created_at' => $m->created_at->toISOString(), 'updated_at' => $m->updated_at->toISOString()];
    }

    private function money(float $n): string
    {
        return number_format($n, 2, '.', '');
    }
}
