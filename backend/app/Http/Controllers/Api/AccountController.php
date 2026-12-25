<?php

namespace App\Http\Controllers\Api;

use App\Models\DeliveryAddress;
use App\Models\Earning;
use App\Models\Order;
use App\Models\PackageType;
use App\Models\PaymentAccount;
use App\Models\PaymentMethod;
use App\Models\Payout;
use App\Models\Setting;
use App\Models\User;
use App\Models\Vendor;
use App\Services\Firebase;
use App\Services\WalletService;
use App\Support\Geo;
use App\Support\Present;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/** Addresses, wallet, points, earnings and payouts of the signed-in user. */
class AccountController extends ApiController
{
    public function __construct(private WalletService $wallet) {}

    // ---- addresses ----

    public function addresses(Request $r)
    {
        $ids = $r->query('vendor_id') ? [$r->query('vendor_id')] : (json_decode((string) $r->query('vendor_ids', '[]'), true) ?: []);
        $vendors = Vendor::whereIn('id', array_filter((array) $ids, 'is_numeric'))->get();
        $reach = fn (DeliveryAddress $a) => $vendors->isEmpty() ? null
            : $vendors->every(fn ($v) => $v->delivery_range <= 0 || Geo::roadKm($v->latitude ?? 0, $v->longitude ?? 0, $a->latitude, $a->longitude) <= $v->delivery_range);
        $q = DeliveryAddress::where('user_id', $r->user()->id)->orderByDesc('is_default')->latest('id');

        if ($r->query('action') === 'default') {
            $a = $q->first();
            abort_unless($a, 400, 'No saved address');

            return Present::address($a, $reach($a));
        }

        return Present::page($q->paginate(100), fn ($a) => Present::address($a, $reach($a)));
    }

    public function saveAddress(Request $r, ?int $id = null)
    {
        $d = $r->validate([
            'name' => 'required|string|max:255', 'description' => 'nullable|string|max:255', 'address' => 'required|string|max:255',
            'city' => 'nullable|string|max:255', 'state' => 'nullable|string|max:255', 'country' => 'nullable|string|max:255',
            'latitude' => 'required|numeric|between:-90,90', 'longitude' => 'required|numeric|between:-180,180', 'is_default' => 'nullable',
        ]);
        $d['is_default'] = $this->flag($d['is_default'] ?? false);
        $mine = DeliveryAddress::where('user_id', $r->user()->id);
        $a = DB::transaction(function () use ($d, $id, $mine, $r) {
            if ($d['is_default']) {
                (clone $mine)->update(['is_default' => false]);
            }
            $a = $id ? $mine->findOrFail($id) : new DeliveryAddress(['user_id' => $r->user()->id]);
            $a->fill($d)->save();

            return $a;
        });

        return $this->ok('Address saved', ['data' => Present::address($a->fresh())]);
    }

    public function deleteAddress(int $id, Request $r)
    {
        DeliveryAddress::where('user_id', $r->user()->id)->findOrFail($id)->delete();

        return $this->ok('Address deleted');
    }

    public function paymentMethods(Request $r)
    {
        $q = PaymentMethod::where('is_active', true)
            ->when($r->query('use_taxi'), fn ($q) => $q->where('use_taxi', true))
            ->when(Setting::get('allow_wallet', '1') !== '1', fn ($q) => $q->where('slug', '!=', 'wallet'));

        return ['data' => $q->get()->map(fn ($m) => Present::paymentMethod($m))];
    }

    public function packageTypes()
    {
        return ['data' => PackageType::withCount('pricings')->where('is_active', true)->get()->map(fn ($t) => Present::packageType($t))];
    }

    // ---- wallet ----

    public function balance(Request $r)
    {
        $w = $r->user()->wallet;

        return ['balance' => $w->balance, 'updated_at' => $w->updated_at->toIso8601String()];
    }

    public function topup()
    {
        // Needs a payment company; until then the admin adds money from the panel.
        abort(400, 'Online top-up is not set up yet. Please contact support to add money.');
    }

    public function transactions(Request $r)
    {
        return Present::page($r->user()->wallet->transactions()->latest('id')->paginate(self::PER_PAGE), fn ($t) => [
            'id' => $t->id, 'amount' => $t->amount, 'reason' => (string) $t->reason, 'ref' => $t->ref,
            // The app parses these two with int.parse, so they must be strings.
            'wallet_id' => (string) $t->wallet_id, 'is_credit' => $t->is_credit ? '1' : '0',
            'payment_method_id' => $t->payment_method_id ? (string) $t->payment_method_id : null,
            'status' => $t->status, 'photo' => null,
        ] + Present::dates($t));
    }

    public function walletAddress(Request $r)
    {
        return ['wallet_address' => $r->user()->wallet->address];
    }

    public function searchWallet(Request $r)
    {
        $k = trim((string) $r->query('keyword'));
        abort_if(strlen($k) < 4, 400, 'Please type at least 4 characters');
        // Exact matches only, so nobody can page through the customer list.
        $users = User::where('is_active', true)->whereKeyNot($r->user()->id)->where('role', '!=', 'admin')
            ->where(fn ($q) => $q->where('email', $k)->orWhere('phone', $k)->orWhere('code', $k)->orWhereHas('wallet', fn ($w) => $w->where('address', $k)))
            ->limit(5)->get();

        return ['users' => $users->map(fn ($u) => ['wallet_address' => $u->wallet->address] + Present::publicUser($u))];
    }

    public function transfer(Request $r)
    {
        abort_unless(Setting::get('wallet_transfer', '1') === '1', 400, 'Wallet transfer is turned off');
        $d = $r->validate(['wallet_address' => 'required_without:email|string', 'email' => 'nullable|string', 'amount' => 'required|numeric|min:0.01', 'password' => 'required|string']);
        $u = $r->user();
        abort_unless(Hash::check($d['password'], $u->password), 400, 'Password is incorrect');
        $to = User::where('is_active', true)->whereKeyNot($u->id)
            ->when(isset($d['wallet_address']), fn ($q) => $q->whereHas('wallet', fn ($w) => $w->where('address', $d['wallet_address'])), fn ($q) => $q->where('email', $d['email']))->first();
        abort_unless($to, 400, 'Receiver not found');
        $amount = round((float) $d['amount'], 2);
        DB::transaction(function () use ($u, $to, $amount) {
            $this->wallet->debit($u, $amount, "Transfer to {$to->name}");
            $this->wallet->credit($to, $amount, "Transfer from {$u->name}");
        });

        return $this->ok('Transfer successful');
    }

    // ---- loyalty points ----

    public function points(Request $r)
    {
        $p = $r->user()->loyaltyPoint()->firstOrCreate([]);

        return ['points' => $p->points ?? 0, 'updated_at' => $p->updated_at->toIso8601String()];
    }

    public function pointReports(Request $r)
    {
        return Present::page($r->user()->loyaltyPoint()->firstOrCreate([])->reports()->latest('id')->paginate(self::PER_PAGE), fn ($x) => [
            'id' => $x->id, 'points' => $x->points, 'amount' => $x->amount, 'order_id' => $x->order_id, 'loyalty_point_id' => $x->loyalty_point_id, 'is_credit' => (int) $x->is_credit,
        ] + Present::dates($x));
    }

    public function withdrawPoints(Request $r)
    {
        $d = $r->validate(['points' => 'required|numeric|min:1']);
        $points = round((float) $d['points'], 2);
        $amount = round($points * (float) Setting::get('point_to_amount', 0.01), 2);
        abort_if($amount < 0.01, 400, 'Too few points to withdraw');
        DB::transaction(function () use ($r, $points, $amount) {
            $lp = $r->user()->loyaltyPoint()->lockForUpdate()->firstOrFail();
            abort_if($lp->points < $points, 400, 'You do not have enough points');
            $lp->decrement('points', $points);
            $lp->reports()->create(['points' => $points, 'amount' => $amount, 'is_credit' => false]);
            $this->wallet->credit($r->user(), $amount, 'Loyalty points');
        });

        return $this->ok('Points added to your wallet');
    }

    // ---- earnings and payouts (drivers and vendors) ----

    private function owner(Request $r): array
    {
        $u = $r->user();
        abort_unless(in_array($u->role, ['driver', 'manager'], true), 403, 'Only drivers and vendors can do this');

        return $u->role === 'manager' ? ['vendor_id' => $u->vendor_id] : ['user_id' => $u->id];
    }

    public function earning(Request $r)
    {
        $e = Earning::firstOrCreate($this->owner($r))->refresh();

        return ['currency' => Present::currency(), 'earning' => $e->only(['id', 'user_id', 'vendor_id', 'amount']) + Present::dates($e)];
    }

    public function paymentAccounts(Request $r)
    {
        $this->owner($r);

        return Present::page(PaymentAccount::where('user_id', $r->user()->id)->latest('id')->paginate(self::PER_PAGE), fn ($a) => $this->account($a));
    }

    public function savePaymentAccount(Request $r, ?int $id = null)
    {
        $this->owner($r);
        $d = $r->validate(['name' => 'required|string|max:255', 'number' => 'required|string|max:100', 'instructions' => 'nullable|string|max:255', 'is_active' => 'nullable']);
        $d['is_active'] = $this->flag($d['is_active'] ?? true);
        $a = $id ? PaymentAccount::where('user_id', $r->user()->id)->findOrFail($id) : new PaymentAccount(['user_id' => $r->user()->id, 'vendor_id' => $r->user()->vendor_id]);
        $a->fill($d)->save();

        return $this->ok('Payment account saved', ['data' => $this->account($a)]);
    }

    private function account(PaymentAccount $a): array
    {
        return ['id' => $a->id, 'name' => $a->name, 'number' => $a->number, 'instructions' => (string) $a->instructions, 'is_active' => (int) $a->is_active] + Present::dates($a);
    }

    public function requestPayout(Request $r)
    {
        $owner = $this->owner($r);
        $d = $r->validate(['amount' => 'required|numeric|min:1', 'payment_account_id' => 'required|integer']);
        $account = PaymentAccount::where('user_id', $r->user()->id)->where('is_active', true)->findOrFail($d['payment_account_id']);
        $amount = round((float) $d['amount'], 2);
        DB::transaction(function () use ($owner, $amount, $account, $r) {
            $e = Earning::where($owner)->lockForUpdate()->first();
            abort_if(! $e || $e->amount < $amount, 400, 'You do not have enough earnings');
            $e->decrement('amount', $amount);
            Payout::create(['user_id' => $r->user()->id, 'vendor_id' => $owner['vendor_id'] ?? null, 'payment_account_id' => $account->id, 'amount' => $amount]);
        });

        return $this->ok('Payout requested');
    }

    // ---- chat push ----

    public function chat(Request $r, Firebase $firebase)
    {
        $d = $r->validate(['title' => 'required|string|max:255', 'body' => 'required|string|max:1000', 'topic' => 'required', 'path' => 'required|string', 'user' => 'nullable', 'peer' => 'nullable']);
        $u = $r->user();
        $d['topic'] = preg_replace('/^vendor_/', 'v_', (string) $d['topic']); // The shop app listens to v_{id}.
        // Path is orders/{code}/...; only people on that order may message each other.
        $order = Order::where('code', explode('/', $d['path'])[1] ?? '')->first();
        $people = $order ? array_filter([(string) $order->user_id, (string) $order->driver_id, "v_{$order->vendor_id}", ...($order->vendor ? $order->vendor->managers()->pluck('id')->map('strval') : [])]) : [];
        $me = $u->role === 'manager' ? "v_{$u->vendor_id}" : (string) $u->id;
        abort_unless(in_array($me, $people, true) && in_array((string) $d['topic'], $people, true), 403, 'You can not message this person');
        $firebase->notifyTopic((string) $d['topic'], $d['title'], $d['body'], ['is_chat' => '1', 'path' => $d['path'], 'user' => json_encode($d['user'] ?? null), 'peer' => json_encode($d['peer'] ?? null)]);

        return $this->ok('Message sent');
    }
}
