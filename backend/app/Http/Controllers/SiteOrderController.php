<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\OrderController;
use App\Models\Order;
use App\Models\PaymentMethod;
use App\Models\Product;
use App\Models\Service;
use App\Models\Setting;
use App\Models\User;
use App\Models\Vendor;
use App\Services\Pricing;
use App\Support\Present;
use App\Support\Site;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Symfony\Component\HttpKernel\Exception\HttpException;

/**
 * Account, basket and checkout of the website. Prices, stock, payment and the order itself go through the
 * controllers and services of the app, so an order from the browser is the same as one from a phone.
 */
class SiteOrderController extends Controller
{
    public function __construct(private Pricing $pricing) {}

    // ---- account ----

    public function login(Request $r)
    {
        $d = $r->validate(['email' => 'required|string', 'password' => 'required|string']);
        $user = User::where('email', $d['email'])->orWhere('phone', $d['email'])->first();
        abort_unless($user && Hash::check($d['password'], $user->password), 400, 'Email or password is incorrect');
        abort_unless($user->role === 'client', 400, 'This page is for customers. Please use the app for this account.');
        abort_unless($user->is_active, 400, 'Your account is waiting for approval or has been turned off');

        return $this->enter($r, $user);
    }

    public function signUp(Request $r)
    {
        // The same rules as in the app. It also makes a key for a phone, which a browser does not need.
        app(AuthController::class)->register($r);
        $user = User::where('email', strtolower((string) $r->input('email')))->firstOrFail();
        $user->tokens()->delete();

        return $this->enter($r, $user);
    }

    private function enter(Request $r, User $user): array
    {
        Auth::guard('site')->login($user);
        $r->session()->regenerate();

        return ['redirect' => $r->session()->pull('url.intended', url('account'))];
    }

    public function logout(Request $r)
    {
        // Only this sign-in: the admin panel may be open in the same browser.
        Auth::guard('site')->logout();
        $r->session()->forget('cart');
        $r->session()->regenerateToken();

        return redirect('/');
    }

    public function account(Request $r)
    {
        $u = $r->user();

        return view('site.account', [
            'user' => $u, 'addresses' => $this->addresses($u), 'wallet' => $u->wallet,
            'moves' => $u->wallet?->transactions()->latest('id')->limit(8)->get() ?? collect(),
        ]);
    }

    // ---- basket ----

    public function cart()
    {
        $shops = collect();
        $gone = false;
        foreach (session('cart', []) as $vendorId => $items) {
            $shop = Vendor::active()->find($vendorId);
            $lines = [];
            foreach ($items as $key => $item) {
                try {
                    abort_unless($shop, 400);
                    $lines[$key] = $this->pricing->lines($shop, [$item])->first();
                } catch (HttpException) {
                    // Sold out or taken off the shelf since it was put into the basket.
                    session()->forget("cart.{$vendorId}.{$key}");
                    $gone = true;
                }
            }
            if ($lines) {
                $shops[] = ['shop' => $shop, 'lines' => $lines, 'sum' => collect($lines)->sum(fn ($l) => $l['price'] * $l['qty'])];
            } else {
                session()->forget("cart.{$vendorId}");
            }
        }

        return view('site.cart', ['shops' => $shops, 'gone' => $gone]);
    }

    public function add(Request $r)
    {
        $d = $r->validate(['product_id' => 'required|integer', 'qty' => 'required|integer|between:1,999', 'options' => 'nullable|array|max:50', 'options.*' => 'integer']);
        $product = Product::active()->with(['vendor.vendorType', 'optionGroups' => fn ($q) => $q->where('is_active', true), 'optionGroups.options'])->find($d['product_id']);
        abort_unless($product && in_array($product->vendor->vendorType->slug, Site::ORDER_HERE, true), 400, 'This product is no longer available');
        $options = $this->chosen($product->optionGroups, $d['options'] ?? []);
        $key = implode('-', [$product->id, ...$options]);
        $cart = session('cart', []);
        abort_if(collect($cart)->flatten(1)->count() >= 100, 400, 'Your basket is full');
        $item = ['product_id' => $product->id, 'options_ids' => $options, 'selected_qty' => $d['qty'] + ($cart[$product->vendor_id][$key]['selected_qty'] ?? 0)];
        $this->pricing->lines($product->vendor, [$item]);
        $cart[$product->vendor_id][$key] = $item;
        session(['cart' => $cart]);

        return ['message' => 'Added to your basket', 'count' => Site::cartCount()];
    }

    public function change(Request $r)
    {
        $d = $r->validate(['shop' => 'required|integer', 'key' => ['required', 'regex:/^\d+(-\d+)*$/'], 'qty' => 'required|integer|between:0,999']);
        $at = "cart.{$d['shop']}.{$d['key']}";
        $item = session($at);
        if ($item && $d['qty'] > 0) {
            $item['selected_qty'] = $d['qty'];
            $this->pricing->lines(Vendor::active()->findOrFail($d['shop']), [$item]);
            session([$at => $item]);
        } elseif ($item) {
            session()->forget($at);
        }

        return ['redirect' => url('cart')];
    }

    /** Checks the choices against the groups of the item: the needed ones made, no more than allowed. */
    private function chosen($groups, array $ids): array
    {
        $ids = array_map('intval', $ids);
        $picked = [];
        foreach ($groups as $g) {
            $mine = $g->options->pluck('id')->intersect($ids)->values();
            abort_if($g->required && $mine->isEmpty(), 400, "Please choose: {$g->name}");
            $most = $g->multiple ? ($g->max_options ?: $g->options->count()) : 1;
            abort_if($mine->count() > $most, 400, "Please choose at most {$most} for {$g->name}");
            array_push($picked, ...$mine);
        }
        sort($picked);

        return $picked;
    }

    // ---- checkout of the basket of one shop ----

    public function checkout(int $shop, Request $r)
    {
        $vendor = Vendor::active()->findOrFail($shop);
        $items = array_values(session("cart.{$shop}", []));
        if (! $items) {
            return redirect('cart');
        }
        try {
            $lines = $this->pricing->lines($vendor, $items);
        } catch (HttpException) {
            return redirect('cart');
        }

        return view('site.checkout', ['shop' => $vendor, 'lines' => $lines] + $this->paying($r));
    }

    public function summary(int $shop, Request $r, OrderController $orders)
    {
        return $this->bill($orders->summary($this->order($shop, $r)));
    }

    public function place(int $shop, Request $r, OrderController $orders)
    {
        return $this->once($r, function () use ($shop, $r, $orders) {
            $answer = $orders->store($this->order($shop, $r));
            session()->forget("cart.{$shop}");

            return $answer;
        });
    }

    /** Replaces what the browser sent by the basket kept here and the few fields a customer chooses. */
    private function order(int $shop, Request $r): Request
    {
        $d = $this->choices($r);
        $pickup = $d['how'] === 'pickup';
        abort_if($pickup && ! Vendor::whereKey($shop)->value('pickup'), 400, 'This shop has no pickup');
        abort_if(! $pickup && blank($d['delivery_address_id'] ?? null) && $r->routeIs('site.place'), 400, 'Please choose a delivery address');

        return $r->replace([
            'vendor_id' => $shop, 'products' => array_values(session("cart.{$shop}", [])), 'pickup' => $pickup,
            'delivery_address_id' => $pickup ? null : ($d['delivery_address_id'] ?? null),
        ] + $this->common($d));
    }

    // ---- booking a service ----

    public function service(int $id, Request $r)
    {
        $s = Service::active()->with(['vendor.vendorType', 'category', 'optionGroups' => fn ($q) => $q->where('is_active', true), 'optionGroups.options'])
            ->whereHas('vendor.vendorType', fn ($q) => $q->whereIn('slug', Site::ORDER_HERE))->findOrFail($id);
        if (! ($u = Site::customer())) {
            // Back to this page after signing in.
            session(['url.intended' => url("services/{$id}")]);
        }
        $r->setUserResolver(fn () => $u);

        return view('site.service', [
            'item' => $s, 'groups' => $s->optionGroups, 'user' => $u,
            'more' => Service::active()->with('vendor')->where('vendor_id', $s->vendor_id)->where('id', '!=', $id)->limit(5)->get(),
        ] + ($u ? $this->paying($r) : []));
    }

    public function serviceSummary(int $id, Request $r, OrderController $orders)
    {
        return $this->bill($orders->serviceSummary($this->booking($id, $r)));
    }

    public function book(int $id, Request $r, OrderController $orders)
    {
        return $this->once($r, fn () => $orders->store($this->booking($id, $r)));
    }

    private function booking(int $id, Request $r): Request
    {
        $d = $this->choices($r);
        $now = $r->routeIs('site.book');
        $extra = $r->validate([
            'hours' => 'nullable|integer|between:1,999', 'options' => 'nullable|array|max:50', 'options.*' => 'integer',
            'pickup_date' => [$now ? 'required' : 'nullable', 'date_format:Y-m-d', 'after_or_equal:today'], 'pickup_time' => [$now ? 'required' : 'nullable', 'date_format:H:i'],
        ], ['pickup_date.required' => 'Please choose a day', 'pickup_time.required' => 'Please choose a time', 'pickup_date.after_or_equal' => 'This day is already over']);
        $s = Service::active()->with(['optionGroups' => fn ($q) => $q->where('is_active', true), 'optionGroups.options'])->findOrFail($id);
        $options = $now ? $this->chosen($s->optionGroups, $extra['options'] ?? []) : ($extra['options'] ?? []);

        return $r->replace([
            'type' => 'service', 'service_id' => $id, 'hours' => $extra['hours'] ?? 1, 'options_ids' => $options,
            'pickup_date' => $extra['pickup_date'] ?? null, 'pickup_time' => isset($extra['pickup_time']) ? $extra['pickup_time'].':00' : null,
            'delivery_address_id' => $s->location ? ($d['delivery_address_id'] ?? null) : null,
        ] + $this->common($d));
    }

    // ---- shared by both ----

    private function choices(Request $r): array
    {
        return $r->validate([
            'how' => 'nullable|in:delivery,pickup', 'delivery_address_id' => 'nullable|integer', 'payment_method_id' => 'nullable|integer',
            'coupon_code' => 'nullable|string|max:50', 'note' => 'nullable|string|max:1000',
        ]) + ['how' => 'delivery'];
    }

    private function common(array $d): array
    {
        return ['payment_method_id' => $d['payment_method_id'] ?? null, 'coupon_code' => $d['coupon_code'] ?? null, 'note' => $d['note'] ?? null];
    }

    private function paying(Request $r): array
    {
        $wallet = Setting::get('allow_wallet', '1') === '1';

        return [
            'addresses' => $this->addresses($r->user()),
            // The others need a payment company that is not connected.
            'methods' => PaymentMethod::where('is_active', true)->get()->filter(fn ($m) => $m->is_cash || ($wallet && $m->slug === 'wallet'))->values(),
            'balance' => (float) ($r->user()->wallet?->balance ?? 0),
        ];
    }

    private function addresses(User $u)
    {
        return \App\Models\DeliveryAddress::where('user_id', $u->id)->orderByDesc('is_default')->latest('id')->get();
    }

    private function bill(array $s): array
    {
        $rows = ['Items' => $s['sub_total'], 'Discount' => -($s['discount'] + ($s['delivery_discount'] ?? 0)), 'Delivery' => $s['delivery_fee'], 'Tax' => $s['tax']];

        return ['rows' => collect($rows)->filter(fn ($v, $k) => $k === 'Items' || abs($v) > 0)->map(fn ($v) => Site::money($v)), 'total' => Site::money($s['total_with_tip'])];
    }

    /** A second press while the first is on its way must not make a second order. */
    private function once(Request $r, callable $make): array
    {
        $lock = Cache::lock('site-order-'.$r->user()->id, 5);
        abort_unless($lock->get(), 409, 'Your order is already being sent');
        try {
            $code = $make()->getData(true)['code'];
        } catch (\Throwable $e) {
            $lock->release();
            throw $e;
        }

        return ['redirect' => url('orders/'.Order::where('code', $code)->value('id')).'?new=1'];
    }

    // ---- orders ----

    public function orders(Request $r)
    {
        return view('site.orders', ['orders' => Order::with('vendor', 'products.product', 'orderService.service')->where('user_id', $r->user()->id)->latest('id')->paginate(12)]);
    }

    public function showOrder(int $id, Request $r)
    {
        $o = Order::with('vendor', 'statuses', 'products.product', 'orderService.service', 'deliveryAddress', 'paymentMethod', 'driver', 'stops.deliveryAddress')->where('user_id', $r->user()->id)->findOrFail($id);
        if ($r->expectsJson()) {
            return ['status' => $o->status];
        }

        return view('site.order', ['o' => $o, 'cancel' => Present::cancellable($o)]);
    }

    public function cancel(int $id, Request $r, OrderController $orders)
    {
        $orders->update($id, $r->replace(['status' => 'cancelled', 'reason' => 'Cancelled by the customer on the website']));

        return ['redirect' => url("orders/{$id}")];
    }
}
