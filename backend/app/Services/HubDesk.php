<?php

namespace App\Services;

use App\Models\HubApp;
use App\Models\HubEntry;
use App\Models\HubItem;
use App\Models\Setting;
use App\Models\User;
use App\Support\Geo;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * The rules of the hub apps: what an order, booking, bid or application costs, whether there is still room,
 * and where the money goes. Prices always come from the database, never from the phone.
 * Money paid from the wallet is held: the seller gets it when the entry is done, the customer when it falls through.
 */
class HubDesk
{
    /** Kinds that can also be paid on the spot. */
    private const CASH = ['cart', 'courier', 'stay', 'slot'];

    private const NEXT = ['pending' => ['confirmed', 'rejected'], 'confirmed' => ['active', 'done', 'rejected'], 'active' => ['done', 'rejected']];

    public function __construct(private WalletService $wallet) {}

    public function place(HubApp $app, User $u, Request $r): HubEntry
    {
        $do = $app->kind === 'property' ? 'slot' : ($app->kind === 'event' ? 'trip' : $app->kind);
        abort_unless(in_array($do, ['cart', 'deal', 'auction', 'classified', 'courier', 'stay', 'hourly', 'slot', 'trip', 'job', 'course', 'bill', 'transfer'], true), 400, 'Nothing can be ordered here');

        return DB::transaction(fn () => $this->{$do}($app, $u, $r));
    }

    private function item(HubApp $app, User $u, Request $r): HubItem
    {
        $id = $r->validate(['item_id' => 'required|integer'])['item_id'];
        // Locked, so two customers cannot take the last place.
        $item = $app->items()->where('is_active', true)->lockForUpdate()->findOrFail($id);
        abort_if($item->user_id === $u->id, 400, 'This is your own entry');
        abort_unless($item->status === 'open', 409, 'This is no longer available');

        return $item;
    }

    private function save(HubApp $app, User $u, array $data, ?HubItem $item = null, string $pay = 'none'): HubEntry
    {
        $amount = round($data['amount'] ?? 0, 2);
        $paid = false;
        if ($amount > 0 && $pay === 'wallet') {
            $this->wallet->debit($u, $amount, "{$app->vendorType->name}: {$data['title']}");
            $paid = true;
        }

        return $app->entries()->create($data + [
            'code' => strtoupper(Str::random(10)), 'user_id' => $u->id, 'hub_item_id' => $item?->id, 'owner_id' => $item?->user_id, 'type' => $app->kind,
        ] + ['paid' => $paid]);
    }

    private function pay(HubApp $app, Request $r): string
    {
        $pay = $r->validate(['pay' => 'nullable|in:wallet,cash'])['pay'] ?? 'wallet';
        abort_if($pay === 'cash' && ! in_array($app->kind, self::CASH, true), 400, 'Please pay with your wallet');

        return $pay;
    }

    private function when(Request $r, string $field = 'date', bool $time = true): Carbon
    {
        $r->validate([$field => 'required|date_format:Y-m-d'] + ($time ? ['time' => 'required|date_format:H:i'] : []));
        $at = Carbon::createFromFormat('Y-m-d H:i', $r->input($field).' '.($time ? $r->input('time') : '00:00'))->startOfMinute();
        abort_if($time ? $at->isPast() : $at->lt(now()->startOfDay()), 422, 'Please choose a time in the future');
        abort_if($at->gt(now()->addYear()), 422, 'This date is too far away');

        return $at;
    }

    /** Pieces already taken in a period. */
    private function taken(HubItem $item, Carbon $from, Carbon $to): int
    {
        return (int) $item->entries()->whereNotIn('status', HubEntry::FREED)->where('starts_at', '<', $to)->where('ends_at', '>', $from)->sum('qty');
    }

    private function cart(HubApp $app, User $u, Request $r): HubEntry
    {
        $d = $r->validate([
            'lines' => 'required|array|min:1|max:50', 'lines.*.item_id' => 'required|integer', 'lines.*.qty' => 'required|integer|min:1|max:99', 'lines.*.options' => 'nullable|array|max:5',
            'address' => 'required|string|max:300', 'note' => 'nullable|string|max:500', 'photo' => 'nullable|image|max:8192',
        ]);
        $at = $app->rule('slots') ? $this->when($r) : null;
        $items = $app->items()->where('is_active', true)->where('status', 'open')->whereIn('id', array_column($d['lines'], 'item_id'))->orderBy('id')->lockForUpdate()->get()->keyBy('id');
        $sum = 0;
        $lines = [];
        $need = [];
        foreach ($d['lines'] as $l) {
            $item = $items[$l['item_id']] ?? null;
            abort_unless($item, 409, 'Something in your cart is no longer available');
            abort_if($item->user_id === $u->id, 400, 'You cannot order from yourself');
            $need[$item->id] = ($need[$item->id] ?? 0) + (int) $l['qty'];
            abort_if($item->stock !== null && $item->stock < $need[$item->id], 409, "Only {$item->stock} left of {$item->title}");
            $chosen = [];
            foreach ($app->rule('options', []) as $key) {
                $choices = array_filter(array_map('trim', explode(',', $item->meta[$key] ?? '')));
                if ($choices) {
                    $pick = $l['options'][$key] ?? null;
                    abort_unless(in_array($pick, $choices, true), 422, "Please choose a {$key} for {$item->title}");
                    $chosen[$key] = $pick;
                }
            }
            $lines[] = ['item_id' => $item->id, 'title' => $item->title, 'qty' => (int) $l['qty'], 'price' => $item->price, 'options' => $chosen];
            $sum += $item->price * $l['qty'];
        }
        abort_if($items->pluck('user_id')->unique()->count() > 1, 422, 'Please order from one seller at a time');
        $rx = $items->contains(fn ($i) => ($i->meta['rx'] ?? 'no') === 'yes');
        abort_if($rx && ! $r->hasFile('photo'), 422, 'Please add a photo of your prescription');
        $min = (float) $app->rule('min_order', 0);
        abort_if($sum < $min, 422, "The smallest order is {$min}");
        foreach ($need as $id => $qty) {
            if ($items[$id]->stock !== null) {
                $items[$id]->decrement('stock', $qty);
            }
        }
        $fee = $sum >= (float) $app->rule('free_from', INF) ? 0 : (float) $app->rule('delivery_fee', 0);
        $first = $items->first();
        $e = $this->save($app, $u, [
            'title' => count($lines) === 1 ? $lines[0]['title'] : count($lines).' items', 'qty' => array_sum(array_column($lines, 'qty')), 'amount' => $sum + $fee, 'starts_at' => $at,
            'data' => ['lines' => $lines, 'fee' => $fee, 'address' => $d['address'], 'note' => $d['note'] ?? null, 'prescription' => $rx], 'owner_id' => $first->user_id,
        ], null, $this->pay($app, $r));
        if ($rx) {
            $e->update(['file' => $r->file('photo')->store('hub', 'local')]);
        }

        return $e;
    }

    private function deal(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        abort_if($item->ends_at?->isPast(), 409, 'This deal has ended');
        abort_if($item->stock === 0, 409, 'All vouchers are gone');
        abort_if($item->entries()->where('user_id', $u->id)->whereNotIn('status', HubEntry::FREED)->exists(), 409, 'You already have this voucher');
        if ($item->stock !== null) {
            $item->decrement('stock');
        }

        return $this->save($app, $u, ['title' => $item->title, 'amount' => $item->price, 'ends_at' => $item->ends_at, 'status' => 'confirmed', 'data' => ['terms' => $item->meta['terms'] ?? null]], $item, 'wallet');
    }

    /** The highest bid is held from the wallet; whoever is outbid gets the money back at once. */
    private function auction(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        abort_if(! $item->ends_at || $item->ends_at->isPast(), 409, 'This auction has ended');
        $bid = round((float) $r->validate(['amount' => 'required|numeric|min:0.01|max:99999999'])['amount'], 2);
        $top = $item->entries()->where('status', 'pending')->orderByDesc('amount')->lockForUpdate()->first();
        $least = $top ? $top->amount + max(0.01, (float) ($item->meta['step'] ?? 1)) : $item->price;
        abort_if($bid < $least, 422, 'The next bid must be at least '.number_format($least, 2));
        if ($top) {
            $this->wallet->credit($top->user, $top->amount, "Outbid: {$item->title}");
            $top->update(['status' => 'outbid', 'settled' => 'refunded']);
        }

        return $this->save($app, $u, ['title' => $item->title, 'amount' => $bid], $item, 'wallet');
    }

    /** Ends auctions whose time is over: the highest bidder wins and the seller is paid when the item is handed over. */
    public function closeAuctions(HubApp $app): void
    {
        foreach ($app->items()->where('status', 'open')->where('ends_at', '<=', now())->pluck('id') as $id) {
            DB::transaction(function () use ($id) {
                $item = HubItem::lockForUpdate()->find($id);
                if ($item?->status === 'open' && $item->ends_at->isPast()) {
                    $top = $item->entries()->where('status', 'pending')->orderByDesc('amount')->first();
                    $top?->update(['status' => 'confirmed']);
                    $item->update(['status' => $top ? 'sold' : 'ended']);
                }
            });
        }
    }

    private function classified(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        $d = $r->validate(['amount' => 'required|numeric|min:0|max:99999999', 'note' => 'nullable|string|max:500']);
        $item->entries()->where('user_id', $u->id)->where('status', 'pending')->update(['status' => 'cancelled']);

        // No money moves here: buyer and seller meet and pay each other.
        return $this->save($app, $u, ['title' => $item->title, 'amount' => $d['amount'], 'data' => ['note' => $d['note'] ?? null]], $item);
    }

    private function courier(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        $d = $this->courierInput($r) + $r->validate(['receiver' => 'required|string|max:120', 'phone' => 'required|string|max:30', 'from' => 'required|string|max:300', 'to' => 'required|string|max:300', 'contents' => 'nullable|string|max:200']);
        $q = $this->courierPrice($item, $d);

        return $this->save($app, $u, ['title' => $item->title, 'amount' => $q['price'], 'data' => array_diff_key($d, array_flip(['from_lat', 'from_lng', 'to_lat', 'to_lng'])) + $q], $item, $this->pay($app, $r));
    }

    public function courierInput(Request $r): array
    {
        return $r->validate(['weight' => 'required|numeric|min:0.1|max:500', 'from_lat' => 'required|numeric|between:-90,90', 'from_lng' => 'required|numeric|between:-180,180', 'to_lat' => 'required|numeric|between:-90,90', 'to_lng' => 'required|numeric|between:-180,180']);
    }

    public function courierPrice(HubItem $item, array $d): array
    {
        $max = (float) ($item->meta['max_kg'] ?? 500);
        abort_if($d['weight'] > $max, 422, "{$item->title} takes parcels up to {$max} kg");
        $km = Geo::roadKm($d['from_lat'], $d['from_lng'], $d['to_lat'], $d['to_lng']);

        return ['km' => $km, 'price' => round($item->price + $d['weight'] * (float) ($item->meta['per_kg'] ?? 0) + $km * (float) ($item->meta['per_km'] ?? 0), 2)];
    }

    private function stay(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        $from = $this->when($r, 'date', false);
        $to = $this->when($r, 'end', false);
        $d = $r->validate(['qty' => 'nullable|integer|min:1|max:20', 'guests' => 'nullable|integer|min:1|max:100', 'extras' => 'nullable|array|max:10', 'note' => 'nullable|string|max:500']);
        $days = (int) $from->diffInDays($to);
        abort_if($days < 1 || $days > 90, 422, 'Please choose between 1 and 90 days');
        $qty = $d['qty'] ?? 1;
        $guests = $d['guests'] ?? 1;
        $fits = (int) ($item->meta['guests'] ?? 100);
        abort_if($guests > $fits * $qty, 422, "This fits {$fits} people each");
        // The busiest day decides; two bookings one after the other do not add up.
        for ($day = $from->copy(); $day->lt($to); $day->addDay()) {
            abort_if($item->stock !== null && $this->taken($item, $day, $day->copy()->addDay()) + $qty > $item->stock, 409, 'Not available on '.$day->format('d M').'. Please choose other dates');
        }
        $extras = [];
        $perDay = $item->price * $qty;
        foreach ($app->rule('extras', []) as $key => $label) {
            if (in_array($key, $d['extras'] ?? [], true) && isset($item->meta[$key])) {
                $perDay += (float) $item->meta[$key];
                $extras[] = $label;
            }
        }

        return $this->save($app, $u, ['title' => $item->title, 'qty' => $qty, 'amount' => $perDay * $days, 'starts_at' => $from, 'ends_at' => $to, 'data' => ['days' => $days, 'guests' => $guests, 'extras' => $extras, 'note' => $d['note'] ?? null]], $item, $this->pay($app, $r));
    }

    private function hourly(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        $from = $this->when($r);
        $d = $r->validate(['hours' => 'required|integer|min:1|max:24', 'reference' => 'required|string|max:30']);
        $to = $from->copy()->addHours((int) $d['hours']);
        abort_if($item->stock !== null && $this->taken($item, $from, $to) >= $item->stock, 409, 'Everything is taken at that time');
        // A charger is paid by energy: hours x power x price per kWh.
        $units = $d['hours'] * (float) ($item->meta['kw'] ?? 1);

        return $this->save($app, $u, ['title' => $item->title, 'amount' => $units * $item->price, 'starts_at' => $from, 'ends_at' => $to, 'status' => 'confirmed',
            'data' => ['hours' => (int) $d['hours'], 'reference' => $d['reference']] + (isset($item->meta['kw']) ? ['kwh' => $units] : [])], $item, 'wallet');
    }

    /** Free places for every start time of a day. */
    public function slots(HubItem $item, string $date): array
    {
        $m = $item->meta ?? [];
        $step = max(10, (int) ($m['step'] ?? 60));
        $busy = $item->entries()->whereNotIn('status', HubEntry::FREED)->whereBetween('starts_at', [$date.' 00:00:00', $date.' 23:59:59'])->selectRaw('starts_at, count(*) n')->groupBy('starts_at')->toBase()->pluck('n', 'starts_at');

        return array_map(function ($min) use ($date, $busy, $item, $step) {
            $at = $date.' '.AppointmentDesk::clock($min);
            $left = max(0, ($item->stock ?? 1) - (int) ($busy[$at.':00'] ?? 0));

            return ['time' => AppointmentDesk::clock($min), 'left' => Carbon::parse($at)->isPast() ? 0 : $left, 'minutes' => $step];
        }, AppointmentDesk::cut($m['open'] ?? '09:00', $m['close'] ?? '18:00', $step));
    }

    private function slot(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        $at = $this->when($r);
        $d = $r->validate(['name' => 'nullable|string|max:120', 'address' => ($app->rule('address') ? 'required' : 'nullable').'|string|max:300', 'note' => 'nullable|string|max:500']);
        $slot = collect($this->slots($item, $at->toDateString()))->firstWhere('time', $at->format('H:i'));
        abort_unless($slot, 422, 'Please choose one of the times shown');
        abort_if($slot['left'] < 1, 409, 'This time has just been taken. Please choose another one');
        $free = $app->kind === 'property';

        return $this->save($app, $u, ['title' => $item->title, 'amount' => $free ? 0 : $item->price, 'starts_at' => $at, 'ends_at' => $at->copy()->addMinutes($slot['minutes']), 'data' => $d], $item, $free ? 'none' : $this->pay($app, $r));
    }

    /** Seats already taken on a flight or a tour day. */
    public function seats(HubItem $item, ?Carbon $day = null): array
    {
        return $item->entries()->whereNotIn('status', HubEntry::FREED)->when($day, fn ($q) => $q->whereDate('starts_at', $day))->get(['qty', 'data'])
            ->reduce(fn ($c, $e) => ['count' => $c['count'] + $e->qty, 'seats' => [...$c['seats'], ...($e->data['seats'] ?? [])]], ['count' => 0, 'seats' => []]);
    }

    /** 4A, 4B ... for as many seats as there are. */
    public static function seatNames(int $n): array
    {
        return array_map(fn ($i) => (intdiv($i, 6) + 1).'ABCDEF'[$i % 6], $n > 0 ? range(0, $n - 1) : []);
    }

    private function trip(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        $d = $r->validate(['people' => 'required|array|min:1|max:9', 'people.*' => 'required|string|max:120', 'seats' => 'nullable|array', 'seats.*' => 'string|max:4|distinct']);
        // A flight or event has its own time; for a tour the customer picks the day.
        $at = $item->starts_at ?? $this->when($r, 'date', false);
        abort_if($item->starts_at?->isPast(), 409, 'This has already started');
        $qty = count($d['people']);
        $taken = $this->seats($item, $item->starts_at ? null : $at);
        abort_if($item->stock !== null && $taken['count'] + $qty > $item->stock, 409, 'Only '.max(0, $item->stock - $taken['count']).' places left');
        $data = ['people' => array_values($d['people'])];
        if ($app->rule('seat_map')) {
            $seats = array_values($d['seats'] ?? []);
            abort_unless(count($seats) === $qty, 422, 'Please choose one seat for each person');
            abort_if(array_diff($seats, self::seatNames($item->stock ?? 0)), 422, 'Unknown seat');
            abort_if(array_intersect($seats, $taken['seats']), 409, 'One of these seats has just been taken');
            $data['seats'] = $seats;
        }

        return $this->save($app, $u, ['title' => $item->title, 'qty' => $qty, 'amount' => $item->price * $qty, 'starts_at' => $at, 'ends_at' => $item->ends_at, 'status' => 'confirmed', 'data' => $data], $item, 'wallet');
    }

    private function job(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        abort_if($item->ends_at?->isPast(), 409, 'Applications are closed');
        abort_if($item->entries()->where('user_id', $u->id)->whereNotIn('status', HubEntry::FREED)->exists(), 409, 'You have already applied');
        $d = $r->validate(['note' => 'required|string|max:3000', 'phone' => 'required|string|max:30', 'photo' => 'nullable|file|mimes:pdf,doc,docx,jpg,jpeg,png|max:8192']);

        return $this->save($app, $u, ['title' => $item->title, 'data' => ['note' => $d['note'], 'phone' => $d['phone']], 'file' => $r->file('photo')?->store('hub', 'local')], $item);
    }

    private function course(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        abort_if($item->entries()->where('user_id', $u->id)->exists(), 409, 'You are already in this course');
        $e = $this->save($app, $u, ['title' => $item->title, 'amount' => $item->price, 'status' => 'active', 'data' => ['done' => []]], $item, 'wallet');
        // All lessons open at once, so the teacher is paid at once.
        if ($e->paid && $e->owner) {
            $this->wallet->credit($e->owner, $e->amount, "Course sold: {$item->title}");
        }
        $e->update(['settled' => $e->paid ? 'paid_out' : null]);

        return $e;
    }

    /** Money is taken now; the office pays the company and marks the bill as done, or sends the money back. */
    private function bill(HubApp $app, User $u, Request $r): HubEntry
    {
        $item = $this->item($app, $u, $r);
        $d = $r->validate(['reference' => 'required|string|max:40|regex:/^[A-Za-z0-9 -]+$/', 'amount' => 'required|numeric|min:1|max:1000000']);
        $digits = (int) ($item->meta['digits'] ?? 0);
        abort_if($digits && strlen(preg_replace('/\W/', '', $d['reference'])) !== $digits, 422, "This number has {$digits} digits");

        return $this->save($app, $u, ['title' => $item->title, 'amount' => $d['amount'], 'data' => ['reference' => $d['reference']]], $item, 'wallet');
    }

    private function transfer(HubApp $app, User $u, Request $r): HubEntry
    {
        abort_unless(Setting::get('wallet_transfer', '1') === '1', 400, 'Wallet transfer is turned off');
        $d = $r->validate(['to' => 'required|string|max:120', 'amount' => 'required|numeric|min:0.01|max:1000000', 'password' => 'required|string', 'note' => 'nullable|string|max:120']);
        abort_unless(Hash::check($d['password'], $u->password), 400, 'Password is incorrect');
        $to = self::find($u, $d['to']);
        abort_unless($to, 404, 'No user with this email, phone or code');
        $amount = round((float) $d['amount'], 2);
        // Wallets are locked in the same order, so two people paying each other cannot block one another.
        \App\Models\Wallet::whereIn('user_id', [$u->id, $to->id])->orderBy('id')->lockForUpdate()->get();
        $e = $this->save($app, $u, ['title' => $to->name, 'amount' => $amount, 'status' => 'done', 'settled' => 'paid_out', 'data' => ['to' => $d['to'], 'note' => $d['note'] ?? null], 'owner_id' => $to->id], null, 'wallet');
        $this->wallet->credit($to, $amount, "{$app->vendorType->name}: from {$u->name}");

        return $e;
    }

    /** Exact matches only, so nobody can page through the customer list. */
    public static function find(User $me, string $key): ?User
    {
        $key = trim($key);

        return $key === '' ? null : User::where('is_active', true)->whereKeyNot($me->id)->where('role', '!=', 'admin')
            ->where(fn ($q) => $q->where('email', $key)->orWhere('phone', $key)->orWhere('code', $key))->first();
    }

    /** Put money into a savings goal, or take it out again. */
    public function goal(HubEntry $e, float $amount, bool $out): HubEntry
    {
        return DB::transaction(function () use ($e, $amount, $out) {
            $e = HubEntry::lockForUpdate()->findOrFail($e->id);
            abort_if($out && $e->amount < $amount, 400, 'There is not that much in this goal');
            $out ? $this->wallet->credit($e->user, $amount, "From goal: {$e->title}") : $this->wallet->debit($e->user, $amount, "To goal: {$e->title}");
            $e->update(['amount' => round($e->amount + ($out ? -$amount : $amount), 2)]);

            return $e;
        });
    }

    public function cancel(HubEntry $e): void
    {
        abort_if(in_array($e->type, ['auction', 'course', 'transfer'], true), 400, 'This cannot be cancelled');
        abort_if($e->starts_at?->isPast(), 409, 'This has already started');
        $this->move($e, ['pending', 'confirmed'], 'cancelled');
    }

    /** The customer has the goods: the held money goes to the seller. */
    public function received(HubEntry $e): void
    {
        abort_unless(in_array($e->type, ['cart', 'auction'], true), 400, 'Nothing to confirm here');
        $this->move($e, ['confirmed', 'active'], 'done');
    }

    /** A seller or the office moves an entry on. A seller cannot release held money for goods; the customer or the office does. */
    public function advance(HubEntry $e, string $to, bool $office = false, ?string $code = null): void
    {
        if ($to === 'done' && ! $office && $e->paid) {
            abort_if(in_array($e->type, ['cart', 'auction'], true), 409, 'The customer confirms this when it arrives');
            abort_if($e->type === 'deal' && strtoupper(trim((string) $code)) !== $e->code, 422, 'Please enter the code on the voucher');
        }
        $from = array_keys(array_filter(self::NEXT, fn ($next) => in_array($to, $next, true)));
        abort_unless($from, 422, 'Unknown status');
        abort_if($e->type === 'auction' && $e->status === 'pending', 409, 'The auction is still running');
        // The money is only paid out once the visit, stay or event has begun.
        abort_if($to === 'done' && $e->starts_at?->isFuture() && ! in_array($e->type, ['cart'], true), 409, 'This has not started yet');
        $this->move($e, $from, $to);
        if ($e->type === 'classified' && $to === 'confirmed') {
            $e->item?->update(['status' => 'sold']);
            HubEntry::where('hub_item_id', $e->hub_item_id)->where('status', 'pending')->whereKeyNot($e->id)->update(['status' => 'rejected']);
        }
    }

    private function move(HubEntry $entry, array $from, string $to): void
    {
        DB::transaction(function () use ($entry, $from, $to) {
            $e = HubEntry::lockForUpdate()->findOrFail($entry->id);
            abort_unless(in_array($e->status, $from, true), 409, 'This can no longer be changed this way');
            $freed = in_array($to, HubEntry::FREED, true);
            $data = ['status' => $to];
            if ($e->paid && ! $e->settled && ($freed || $to === 'done')) {
                if ($freed) {
                    $this->wallet->credit($e->user, $e->amount, "Refund: {$e->title}");
                } elseif ($e->owner) {
                    $this->wallet->credit($e->owner, $e->amount, "Sold: {$e->title}");
                }
                $data['settled'] = $freed ? 'refunded' : 'paid_out';
            }
            if ($freed) {
                foreach ($e->type === 'cart' ? $e->data['lines'] : ($e->type === 'deal' ? [['item_id' => $e->hub_item_id, 'qty' => 1]] : []) as $l) {
                    HubItem::whereKey($l['item_id'])->whereNotNull('stock')->increment('stock', $l['qty']);
                }
            }
            $steps = $e->data ?? [];
            $steps['steps'][] = ['status' => $to, 'at' => now()->format('Y-m-d H:i')];
            $e->update($data + ['data' => $steps]);
        });
        $entry->refresh();
    }
}
