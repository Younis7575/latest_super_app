<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Api\ApiController;
use App\Models\HubApp;
use App\Models\HubEntry;
use App\Models\HubItem;
use App\Models\HubMember;
use App\Models\User;
use App\Services\Firebase;
use App\Services\HubDesk;
use App\Support\Present;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

/** Apps 40 and up: what is on offer, registering, adding entries, ordering and selling. */
class HubController extends ApiController
{
    public function __construct(protected HubDesk $desk) {}

    protected function app(string $slug): HubApp
    {
        return HubApp::with('vendorType')->whereHas('vendorType', fn ($q) => $q->where('slug', $slug)->where('is_active', true))->firstOrFail();
    }

    protected function member(HubApp $app, User $u): HubMember
    {
        $m = $app->members()->where('user_id', $u->id)->first();
        abort_unless($m, 403, 'Please register in this app first');

        return $m;
    }

    public function show(string $slug)
    {
        $app = $this->app($slug);
        $u = $this->maybeUser();
        if ($app->kind === 'auction') {
            $this->desk->closeAuctions($app);
        }
        $member = $u ? $app->members()->where('user_id', $u->id)->first() : null;
        $fields = [];
        foreach ((array) config("hub.kinds.{$app->kind}.fields") + (array) $app->fields as $key => [$label, $type]) {
            $fields[] = compact('key', 'label', 'type');
        }

        return [
            'slug' => $slug, 'name' => $app->vendorType->name, 'color' => $app->vendorType->color, 'accent' => $app->accent, 'dark' => $app->dark,
            'logo' => Present::image($app->vendorType->logo), 'tagline' => $app->tagline ?? '', 'kind' => $app->kind, 'style' => $app->style,
            'config' => (object) ($app->config ?? []), 'fields' => $fields, 'can_partner' => $app->allows('partner'), 'can_add' => $this->mayAdd($app, $member),
            'groups' => $app->groups()->orderBy('sort')->orderBy('id')->get(['id', 'name']),
            'featured' => $this->items($app, $u)->where('featured', true)->limit(8)->get()->map(fn ($i) => $this->item($i)),
            'currency' => Present::currency()['symbol'],
            'member' => $member?->only(['name', 'phone', 'city', 'business', 'about', 'partner']),
            'balance' => $u ? (float) $u->wallet?->balance : null,
            'user' => $u ? ['id' => $u->id, 'name' => $u->name, 'phone' => (string) $u->phone] : null,
        ];
    }

    private function mayAdd(HubApp $app, ?HubMember $m): bool
    {
        return $m && ($app->allows('anyone') || ($app->allows('partner') && $m->partner === 'approved'));
    }

    private function items(HubApp $app, ?User $u)
    {
        return $app->items()->where('is_active', true)->with('group', 'user')->withAvg('reviews', 'stars')->withCount('reviews')
            ->withMax(['entries as top_bid' => fn ($q) => $q->where('type', 'auction')->whereIn('status', ['pending', 'confirmed', 'active', 'done'])], 'amount')
            ->withCount(['entries as bids' => fn ($q) => $q->where('type', 'auction')])
            ->when($u, fn ($q) => $q->withExists(['savers as saved' => fn ($s) => $s->whereKey($u->id)]));
    }

    private function item(HubItem $i): array
    {
        return [
            'id' => $i->id, 'title' => $i->title, 'subtitle' => $i->subtitle ?? '', 'description' => $i->description ?? '', 'photo' => $i->photo ? Present::image($i->photo) : null,
            'price' => $i->price, 'old_price' => $i->old_price, 'unit' => $i->unit ?? '', 'stock' => $i->stock, 'address' => $i->address ?? '', 'lat' => $i->lat, 'lng' => $i->lng,
            'starts_at' => $i->starts_at?->format('Y-m-d H:i:s'), 'ends_at' => $i->ends_at?->format('Y-m-d H:i:s'), 'seconds_left' => $i->ends_at ? max(0, (int) now()->diffInSeconds($i->ends_at)) : null,
            'meta' => (object) ($i->meta ?? []), 'status' => $i->status, 'is_active' => $i->is_active, 'group_id' => $i->hub_group_id, 'group' => $i->group?->name ?? '',
            'owner' => $i->user ? ['id' => $i->user->id, 'name' => $i->user->name] : null,
            'stars' => round((float) $i->reviews_avg_stars, 1), 'reviews' => (int) $i->reviews_count, 'saved' => (bool) $i->saved,
            'top_bid' => $i->top_bid === null ? null : (float) $i->top_bid, 'bids' => (int) $i->bids,
        ];
    }

    public function index(string $slug, Request $r)
    {
        $app = $this->app($slug);
        $u = $this->maybeUser();
        $r->validate(['q' => 'nullable|string|max:100', 'group' => 'nullable|integer', 'sort' => 'nullable|in:cheap,dear,new,rating', 'from' => 'nullable|numeric', 'to' => 'nullable|numeric']);
        $q = $this->items($app, $u);
        if ($r->boolean('mine')) {
            abort_unless($u, 401, 'Please login first');
            $q = $app->items()->where('user_id', $u->id)->with('group', 'user')->withAvg('reviews', 'stars')->withCount('reviews');
        } elseif (! $r->boolean('saved')) {
            $q->where('status', 'open');
        }
        if ($r->boolean('saved')) {
            abort_unless($u, 401, 'Please login first');
            $q->whereHas('savers', fn ($s) => $s->whereKey($u->id));
        }
        if (filled($r->q)) {
            $like = '%'.addcslashes($r->q, '%_\\').'%';
            $q->where(fn ($w) => $w->where('title', 'like', $like)->orWhere('subtitle', 'like', $like)->orWhere('address', 'like', $like)->orWhere('description', 'like', $like));
        }
        $q->when($r->group, fn ($w, $g) => $w->where('hub_group_id', $g))->when($r->from, fn ($w, $v) => $w->where('price', '>=', $v))->when($r->to, fn ($w, $v) => $w->where('price', '<=', $v));
        match ($r->sort) {
            'cheap' => $q->orderBy('price'), 'dear' => $q->orderByDesc('price'), 'new' => $q->latest('id'), 'rating' => $q->orderByDesc('reviews_avg_stars'),
            default => $q->orderBy('sort')->when(in_array($app->kind, ['event', 'auction'], true), fn ($w) => $w->orderBy($app->kind === 'event' ? 'starts_at' : 'ends_at')),
        };

        return Present::page($q->orderBy('id')->paginate(30), fn ($i) => $this->item($i));
    }

    public function itemPage(string $slug, int $id)
    {
        $app = $this->app($slug);
        $u = $this->maybeUser();
        if ($app->kind === 'auction') {
            $this->desk->closeAuctions($app);
        }
        $i = $this->items($app, $u)->findOrFail($id);
        $mine = $u ? $app->entries()->where('hub_item_id', $id)->where('user_id', $u->id)->latest('id')->first() : null;
        $d = $this->item($i) + [
            'review_list' => $i->reviews()->with('user')->latest('id')->limit(20)->get()->map(fn ($x) => ['name' => $x->user->name, 'stars' => $x->stars, 'text' => $x->text ?? '', 'at' => $x->updated_at->format('d M Y')]),
            'my_entry' => $mine ? $this->entry($mine, $u) : null,
        ];
        if ($app->kind === 'auction') {
            // First letters only: bidders do not see who the others are.
            $d['bid_list'] = $i->entries()->with('user')->orderByDesc('amount')->limit(10)->get()->map(fn ($b) => ['name' => mb_substr($b->user->name, 0, 1).'***', 'amount' => $b->amount, 'at' => $b->created_at->format('d M, H:i'), 'mine' => $b->user_id === $u?->id]);
        }
        if (in_array($app->kind, ['trip', 'event'], true) && $i->starts_at) {
            $s = $this->desk->seats($i);
            $d['left'] = $i->stock === null ? null : max(0, $i->stock - $s['count']);
            $d['seats'] = $app->rule('seat_map') ? array_map(fn ($n) => ['name' => $n, 'taken' => in_array($n, $s['seats'], true)], HubDesk::seatNames($i->stock ?? 0)) : [];
        }

        return $d;
    }

    public function slots(string $slug, int $id, Request $r)
    {
        $r->validate(['date' => 'required|date_format:Y-m-d']);

        return ['data' => $this->desk->slots($this->app($slug)->items()->where('is_active', true)->findOrFail($id), $r->date)];
    }

    public function quote(string $slug, Request $r)
    {
        $app = $this->app($slug);
        abort_unless($app->kind === 'courier', 404, 'Not found');
        $d = $this->desk->courierInput($r);

        return ['data' => $app->items()->where('is_active', true)->where('status', 'open')->orderBy('sort')->get()
            ->filter(fn ($i) => $d['weight'] <= (float) ($i->meta['max_kg'] ?? 500))->values()
            ->map(fn ($i) => ['item' => $this->item($i)] + $this->desk->courierPrice($i, $d))];
    }

    // ---- registering ----

    public function join(string $slug, Request $r)
    {
        $app = $this->app($slug);
        $d = $r->validate(['name' => 'required|string|max:120', 'phone' => 'required|string|max:30', 'city' => 'nullable|string|max:80', 'as_partner' => 'nullable', 'business' => 'nullable|string|max:120', 'about' => 'nullable|string|max:1000']);
        $wants = $this->flag($d['as_partner'] ?? false);
        unset($d['as_partner']);
        $m = $app->members()->firstOrNew(['user_id' => $r->user()->id]);
        if ($wants) {
            abort_unless($app->allows('partner'), 400, 'Sellers cannot register in this app');
            $r->validate(['business' => 'required|string|max:120']);
            if ($m->partner !== 'approved') {
                $m->partner = $app->rule('auto_approve', true) ? 'approved' : 'pending';
            }
        }
        $m->fill($d)->save();

        return $this->ok($m->partner === 'pending' ? 'Thank you. We will check your request' : 'You are registered', ['member' => $m->only(['name', 'phone', 'city', 'business', 'about', 'partner'])]);
    }

    // ---- entries of sellers and users ----

    private function input(HubApp $app, Request $r): array
    {
        $dated = in_array($app->kind, ['auction', 'event'], true);
        $d = $r->validate([
            'title' => 'required|string|max:200', 'subtitle' => 'nullable|string|max:200', 'description' => 'nullable|string|max:5000', 'price' => 'required|numeric|min:0|max:99999999',
            'group_id' => 'nullable|integer', 'unit' => 'nullable|string|max:30', 'stock' => 'nullable|integer|min:0|max:100000', 'address' => 'nullable|string|max:255',
            'lat' => 'nullable|numeric|between:-90,90', 'lng' => 'nullable|numeric|between:-180,180', 'photo' => 'nullable|image|max:8192', 'meta' => 'nullable|array', 'meta.*' => 'nullable|string|max:5000',
            'starts_at' => ($app->kind === 'event' ? 'required' : 'nullable').'|date|after:now', 'ends_at' => ($app->kind === 'auction' ? 'required' : 'nullable').'|date|after:now'.($app->kind === 'event' ? '|after:starts_at' : ''),
        ]);
        abort_if(filled($d['group_id'] ?? null) && ! $app->groups()->whereKey($d['group_id'])->exists(), 422, 'Unknown category');
        $known = (array) config("hub.kinds.{$app->kind}.fields") + (array) $app->fields;
        $d['meta'] = array_filter(array_intersect_key($d['meta'] ?? [], $known), fn ($v) => filled($v));
        foreach ($d['meta'] as $key => $v) {
            abort_if($known[$key][1] === 'number' && (! is_numeric($v) || $v < 0), 422, $known[$key][0].' must be a number');
        }
        $d['hub_group_id'] = $d['group_id'] ?? null;
        unset($d['group_id'], $d['photo']);
        if (! $dated) {
            unset($d['starts_at'], $d['ends_at']);
        }
        if ($r->hasFile('photo')) {
            $d['photo'] = $r->file('photo')->store('hub', 'public');
        }

        return $d;
    }

    public function store(string $slug, Request $r)
    {
        $app = $this->app($slug);
        $u = $r->user();
        abort_unless($this->mayAdd($app, $this->member($app, $u)), 403, 'Please register as a seller first');
        $i = $app->items()->create($this->input($app, $r) + ['user_id' => $u->id, 'is_active' => (bool) $app->rule('auto_publish', true)]);

        return $this->ok($i->is_active ? 'Your entry is online' : 'We will check your entry and put it online', ['data' => $this->item($i->refresh())]);
    }

    private function own(HubApp $app, int $id, User $u): HubItem
    {
        return $app->items()->where('user_id', $u->id)->findOrFail($id);
    }

    public function update(string $slug, int $id, Request $r)
    {
        $app = $this->app($slug);
        $i = $this->own($app, $id, $r->user());
        abort_if($app->kind === 'auction' && $i->entries()->exists(), 409, 'There are bids already');
        $i->update($this->input($app, $r));

        return $this->ok('Saved', ['data' => $this->item($i->refresh())]);
    }

    public function destroy(string $slug, int $id, Request $r)
    {
        $i = $this->own($this->app($slug), $id, $r->user());
        abort_if($i->entries()->whereIn('status', ['pending', 'confirmed', 'active'])->exists(), 409, 'There are open orders for this entry');
        $i->delete();

        return $this->ok('Deleted');
    }

    public function save(string $slug, int $id, Request $r)
    {
        $i = $this->app($slug)->items()->findOrFail($id);

        return $this->ok('Saved', ['saved' => (bool) $i->savers()->toggle($r->user()->id)['attached']]);
    }

    public function review(string $slug, int $id, Request $r)
    {
        $app = $this->app($slug);
        $d = $r->validate(['stars' => 'required|integer|between:1,5', 'text' => 'nullable|string|max:1000']);
        $i = $app->items()->findOrFail($id);
        // An order holds several items; everything else belongs to one.
        $used = $app->entries()->where('user_id', $r->user()->id)->whereIn('status', ['active', 'done'])
            ->where(fn ($q) => $q->where('hub_item_id', $id)->orWhereJsonContains('data->lines', ['item_id' => $id]))->exists();
        abort_unless($used, 403, 'You can review this after you have used it');
        $i->reviews()->updateOrCreate(['user_id' => $r->user()->id], $d);

        return $this->ok('Thank you for your review');
    }

    // ---- orders ----

    protected function entry(HubEntry $e, User $viewer): array
    {
        $sells = $e->owner_id === $viewer->id && $e->user_id !== $viewer->id;

        return [
            // A voucher's code proves the customer is there, so the seller does not get to see it.
            'id' => $e->id, 'code' => $sells && $e->type === 'deal' ? '' : $e->code, 'type' => $e->type, 'title' => $e->title, 'qty' => $e->qty, 'amount' => $e->amount, 'status' => $e->status, 'status_label' => HubEntry::STATUSES[$e->status] ?? $e->status,
            'item_id' => $e->hub_item_id, 'starts_at' => $e->starts_at?->format('Y-m-d H:i:s'), 'ends_at' => $e->ends_at?->format('Y-m-d H:i:s'), 'data' => (object) ($e->data ?? []),
            'paid' => $e->paid, 'settled' => $e->settled, 'has_file' => (bool) $e->file, 'file_size' => (int) $e->file_size, 'created_at' => $e->created_at->format('Y-m-d H:i:s'), 'updated_at' => $e->updated_at->format('Y-m-d H:i:s'),
            'person' => $sells ? ($e->user ? ['id' => $e->user->id, 'name' => $e->user->name, 'phone' => (string) $e->user->phone] : null) : ($e->owner ? ['id' => $e->owner->id, 'name' => $e->owner->name] : null),
        ];
    }

    public function order(string $slug, Request $r, Firebase $firebase)
    {
        $app = $this->app($slug);
        $this->member($app, $r->user());
        $e = $this->desk->place($app, $r->user(), $r)->refresh();
        if ($e->owner_id) {
            $firebase->notifyTopic((string) $e->owner_id, $app->vendorType->name, "New: {$e->title}");
        }

        return $this->ok('Done', ['data' => $this->entry($e, $r->user())]);
    }

    public function orders(string $slug, Request $r)
    {
        $app = $this->app($slug);
        if ($app->kind === 'auction') {
            $this->desk->closeAuctions($app);
        }
        $side = $r->boolean('sales') ? 'owner_id' : 'user_id';

        return Present::page($app->entries()->where('type', $app->kind)->where($side, $r->user()->id)->with('user', 'owner')->latest('id')->paginate(self::PER_PAGE), fn ($e) => $this->entry($e, $r->user()));
    }

    /** cancel and received are the customer's; the rest is the seller's. */
    public function move(string $slug, int $id, Request $r, Firebase $firebase)
    {
        $app = $this->app($slug);
        $d = $r->validate(['status' => 'required|in:confirmed,active,done,rejected,cancelled,received', 'code' => 'nullable|string|max:14']);
        $customer = in_array($d['status'], ['cancelled', 'received'], true);
        $e = $app->entries()->where('type', $app->kind)->where($customer ? 'user_id' : 'owner_id', $r->user()->id)->findOrFail($id);
        match ($d['status']) {
            'cancelled' => $this->desk->cancel($e),
            'received' => $this->desk->received($e),
            default => $this->desk->advance($e, $d['status'], false, $d['code'] ?? null),
        };
        if ($to = $customer ? $e->owner_id : $e->user_id) {
            $firebase->notifyTopic((string) $to, $app->vendorType->name, "{$e->title}: ".HubEntry::STATUSES[$e->status]);
        }

        return $this->ok('Saved', ['data' => $this->entry($e, $r->user())]);
    }

    /** Prescriptions, CVs, health papers and stored files are private: only the two sides get them. */
    public function file(string $slug, int $id, Request $r)
    {
        $e = $this->app($slug)->entries()->whereNotNull('file')->where(fn ($q) => $q->where('user_id', $r->user()->id)->orWhere('owner_id', $r->user()->id))->findOrFail($id);
        abort_unless(Storage::disk('local')->exists($e->file), 404, 'Not found');

        return Storage::disk('local')->download($e->file, preg_replace('/[^\w. -]/', '_', $e->data['name'] ?? basename($e->file)));
    }

    public function money(string $slug, Request $r)
    {
        $this->app($slug);

        return Present::page($r->user()->wallet->transactions()->latest('id')->paginate(self::PER_PAGE), fn ($t) => ['id' => $t->id, 'amount' => (float) $t->amount, 'credit' => (bool) $t->is_credit, 'reason' => $t->reason ?? '', 'at' => $t->created_at->format('d M Y, H:i')]);
    }
}
