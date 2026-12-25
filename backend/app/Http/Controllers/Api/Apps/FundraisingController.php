<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Api\ApiController;
use App\Models\FundraisingCampaign;
use App\Models\FundraisingDonation;
use App\Models\FundraisingEvent;
use App\Models\FundraisingEventCategory;
use App\Services\WalletService;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/** Campaigns, events and donations. Money amounts are text in this app. */
class FundraisingController extends ApiController
{
    /** The app builds {api address}/{image_path}/{image}, so ".." leads from /api to the site's root. */
    private const PICTURES = ['default_image' => 'img/placeholder.png', 'image_path' => '..'];

    public function dashboard()
    {
        return ['campaigns' => self::PICTURES + ['data' => $this->list()]];
    }

    public function campaigns()
    {
        return ['data' => self::PICTURES + ['campaigns' => $this->list()]];
    }

    public function campaign(Request $r)
    {
        $c = FundraisingCampaign::where('is_active', true)->withSum('donations', 'amount')->findOrFail($r->integer('id'));

        return ['data' => self::PICTURES + ['campaign' => $this->present($c)]];
    }

    public function events()
    {
        $events = $this->visibleEvents()->orderByDesc('starts_at')->limit(100)->get();
        $list = fn (Collection $e) => self::PICTURES + ['events' => $e->map($this->presentEvent(...))->values()];

        return [
            'success' => ['Events'],
            'data' => [
                'events' => $list($events),
                'recent_events' => $list($events->sortByDesc('id')->take(5)),
                'categories' => FundraisingEventCategory::where('is_active', true)->orderBy('name')->get()->map(fn ($c) => [
                    'id' => $c->id, 'name' => $c->name, 'slug' => $c->slug, 'type' => 1, 'status' => 1,
                    'created_at' => $c->created_at->toISOString(), 'updated_at' => $c->updated_at->toISOString(),
                ]),
            ],
        ];
    }

    public function event(Request $r)
    {
        return self::PICTURES + ['event' => $this->presentEvent($this->visibleEvents()->findOrFail($r->integer('id')))];
    }

    public function donate(Request $r, WalletService $wallet)
    {
        $d = $r->validate(['campaign_id' => 'required|integer', 'amount' => 'required|numeric|decimal:0,2|min:1|max:100000', 'payment_method' => 'nullable|in:wallet']);
        $campaign = FundraisingCampaign::where('is_active', true)->findOrFail($d['campaign_id']);

        DB::transaction(function () use ($r, $d, $campaign, $wallet) {
            $paid = $wallet->debit($r->user(), (float) $d['amount'], Str::limit("Donation: {$campaign->title}", 200));
            $campaign->donations()->create(['user_id' => $r->user()->id, 'amount' => $paid->amount, 'wallet_transaction_id' => $paid->id]);
        });

        return ['message' => ['success' => ['Thank you for your donation']]];
    }

    public function history(Request $r)
    {
        $list = FundraisingDonation::where('user_id', $r->user()->id)->with('campaign')->latest('id')->limit(200)->get();

        return ['data' => self::PICTURES + ['donation_histories' => $list->map(fn ($d) => [
            'image' => $this->picture($d->campaign->image), 'title' => $d->campaign->title,
            // This screen shows plain text.
            'desc' => Str::limit(html_entity_decode(strip_tags($d->campaign->description), ENT_QUOTES), 150),
            'amount' => $this->money($d->amount), 'created_at' => $d->created_at->toISOString(),
        ])]];
    }

    private function list(): Collection
    {
        return FundraisingCampaign::where('is_active', true)->withSum('donations', 'amount')->latest('id')->limit(100)->get()
            // The cards show the first 60 characters as they are, so a cut-off tag would be visible.
            ->map(fn ($c) => ['desc' => $this->plain($c->description)] + $this->present($c));
    }

    private function visibleEvents()
    {
        return FundraisingEvent::where('is_active', true)->whereHas('category', fn ($q) => $q->where('is_active', true));
    }

    private function present(FundraisingCampaign $c): array
    {
        $raised = (float) $c->donations_sum_amount;

        return [
            'id' => $c->id, 'slug' => $c->slug, 'title' => $c->title, 'desc' => $c->description,
            'our_goal' => $this->money($c->goal), 'raised' => $this->money($raised), 'to_go' => $this->money(max(0, $c->goal - $raised)),
            'image' => $this->picture($c->image), 'status' => 1,
            'created_at' => $c->created_at->toISOString(), 'updated_at' => $c->updated_at->toISOString(),
        ];
    }

    private function presentEvent(FundraisingEvent $e): array
    {
        return [
            'id' => $e->id, 'category_id' => $e->fundraising_event_category_id, 'slug' => $e->slug, 'title' => $e->title, 'details' => $e->details,
            'tags' => [], 'image' => $this->picture($e->image), 'status' => 1,
            // The app prints created_at as the day of the event.
            'created_at' => $e->starts_at->toISOString(), 'updated_at' => $e->updated_at->toISOString(),
        ];
    }

    private function picture(?string $path): string
    {
        return $path ? "storage/{$path}" : self::PICTURES['default_image'];
    }

    private function plain(?string $html): string
    {
        return Str::squish(html_entity_decode(strip_tags(str_replace('<', ' <', (string) $html)), ENT_QUOTES));
    }

    private function money(float $n): string
    {
        return number_format($n, 2, '.', '');
    }
}
