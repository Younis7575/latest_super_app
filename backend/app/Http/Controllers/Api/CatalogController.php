<?php

namespace App\Http\Controllers\Api;

use App\Models\Banner;
use App\Models\Category;
use App\Models\Coupon;
use App\Models\Favourite;
use App\Models\FlashSale;
use App\Models\Order;
use App\Models\Product;
use App\Models\ProductReview;
use App\Models\Review;
use App\Models\Service;
use App\Models\Tag;
use App\Models\User;
use App\Models\Vendor;
use App\Support\Present;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\Request;

/** Everything a customer can browse. */
class CatalogController extends ApiController
{
    public function banners(Request $r)
    {
        $list = Banner::with(['category.vendorType', 'vendor.vendorType'])->where('is_active', true)
            ->when($r->query('vendor_type_id'), fn ($q, $id) => $q->where('vendor_type_id', $id), fn ($q) => $q->where('featured', true))
            ->orderBy('sort')->limit(20)->get();

        return ['data' => $list->map(fn ($b) => Present::banner($b))];
    }

    public function categories(Request $r)
    {
        $q = Category::with(['vendorType', 'children'])->where('is_active', true)
            ->when($r->query('vendor_type_id'), fn ($q, $id) => $q->where('vendor_type_id', $id))
            ->when($r->query('type') === 'sub', fn ($q) => $q->whereNotNull('parent_id'), fn ($q) => $q->whereNull('parent_id'))
            ->when($r->query('category_id'), fn ($q, $id) => $q->where('parent_id', $id))
            ->orderBy('sort')->orderBy('id');

        return Present::page($q->paginate($r->query('page') ? 20 : 200), fn ($c) => Present::category($c, true));
    }

    public function vendors(Request $r)
    {
        $q = $this->vendorList($r)
            ->when($r->query('category_id'), fn ($q, $id) => $q->whereHas('categories', fn ($c) => $c->where('categories.id', $id)));
        match ($r->query('type')) {
            'top', 'rated' => $q->orderByDesc('reviews_avg_rating')->orderByDesc('reviews_count'),
            'best' => $q->withCount(['orders as done_count' => fn ($o) => $o->where('status', 'delivered')])->orderByDesc('done_count'),
            'featured' => $q->where('featured', true),
            'new' => $q->latest('vendors.id'),
            default => null,
        };

        return Present::page($q->orderByDesc('is_open')->orderBy('vendors.id')->paginate(self::PER_PAGE), fn ($v) => Present::vendor($v));
    }

    public function vendor(int $id, Request $r)
    {
        $v = Present::vendorQuery(Vendor::active())->findOrFail($id);

        return Present::vendor($v, $r->query('type') !== 'brief');
    }

    public function vendorReviews(Request $r)
    {
        $d = $r->validate(['vendor_id' => 'required|integer']);
        $q = Review::with(['user', 'vendor.vendorType'])->has('user')->where('vendor_id', $d['vendor_id'])->latest();

        return Present::page($q->paginate(self::PER_PAGE), fn ($x) => [
            'id' => $x->id, 'rating' => $x->rating, 'review' => (string) $x->review, 'user_id' => $x->user_id, 'vendor_id' => $x->vendor_id,
            'driver_id' => $x->driver_id, 'order_id' => $x->order_id, 'photo' => Present::image($x->user->photo),
            'user' => Present::publicUser($x->user), 'vendor' => Present::vendor($x->vendor),
        ] + Present::dates($x));
    }

    public function products(Request $r)
    {
        // The vendor section of the app uses the same address for "my products".
        if ($r->query('type') === 'vendor') {
            $u = $this->maybeUser();
            abort_unless($u?->role === 'manager' && $u->vendor_id, 403, 'Only vendors can do this');
            $q = Present::productQuery(Product::query())->with(['menus', 'category', 'subcategory'])->where('vendor_id', $u->vendor_id)
                ->when($r->query('keyword'), fn ($q, $k) => $q->where('name', 'like', "%{$k}%"))->latest('id');

            return Present::page($q->paginate(self::PER_PAGE), fn ($p) => Present::product($p, true));
        }

        $q = $this->productList($r);
        match (strtolower((string) $r->query('type'))) {
            'best' => $q->withCount(['orderProducts as sold' => fn ($o) => $o->whereHas('order', fn ($x) => $x->where('status', 'delivered'))])->orderByDesc('sold'),
            'you', 'random' => $q->orderByRaw('crc32(concat(products.id, ?))', [now()->toDateString()]),
            'flash' => $q->where('discount_price', '>', 0),
            'new' => $q->latest('products.id'),
            default => null,
        };

        return Present::page($q->orderBy('products.id')->paginate(self::PER_PAGE), fn ($p) => Present::product($p));
    }

    public function product(int $id)
    {
        $u = $this->maybeUser();
        $mine = $u?->role === 'manager' ? $u->vendor_id : 0;
        $p = Present::productQuery(Product::query())->with(['menus', 'category', 'subcategory'])
            ->where(fn ($q) => $q->where('vendor_id', $mine)->orWhere(fn ($w) => $w->active()))->findOrFail($id);

        return Present::product($p, true);
    }

    public function services(Request $r)
    {
        $q = $this->serviceList($r);

        // Without a page number the app expects a plain list.
        return $r->integer('page') > 0
            ? Present::page($q->paginate(self::PER_PAGE), fn ($s) => Present::service($s))
            : $q->limit(100)->get()->map(fn ($s) => Present::service($s));
    }

    public function service(int $id)
    {
        return Present::service(Present::serviceQuery(Service::active())->findOrFail($id));
    }

    public function search(Request $r)
    {
        return match ($r->query('type')) {
            'service' => Present::page($this->serviceList($r)->paginate(self::PER_PAGE), fn ($s) => Present::service($s)),
            'vendor' => Present::page($this->vendorList($r)->orderBy('vendors.id')->paginate(self::PER_PAGE), fn ($v) => Present::vendor($v)),
            default => Present::page($this->sort($this->productList($r), $r)->paginate(self::PER_PAGE), fn ($p) => Present::product($p)),
        };
    }

    public function searchData(Request $r)
    {
        $prices = Product::active()->when($r->query('vendor_type_id'), fn ($q, $id) => $q->whereHas('vendor', fn ($v) => $v->where('vendor_type_id', $id)))
            ->selectRaw('min(price) lo, max(price) hi')->first();

        return ['price_range' => [(float) ($prices->lo ?? 0), (float) max($prices->hi ?? 0, ($prices->lo ?? 0) + 1)], 'tags' => $this->tags($r)];
    }

    public function tags(Request $r)
    {
        return Tag::when($r->query('vendor_type_id'), fn ($q, $id) => $q->where(fn ($w) => $w->where('vendor_type_id', $id)->orWhereNull('vendor_type_id')))
            ->orderBy('in_order')->get()->map(fn ($t) => Present::tag($t));
    }

    public function flashSales(Request $r)
    {
        return FlashSale::with(['products' => fn ($q) => Present::productQuery($q->getQuery())->where('products.is_active', true)])
            ->where('is_active', true)->where('expires_at', '>', now())
            ->when($r->query('vendor_type_id'), fn ($q, $id) => $q->where('vendor_type_id', $id))->get()
            ->map(fn ($f) => [
                'id' => $f->id, 'name' => $f->name, 'vendor_type_id' => $f->vendor_type_id, 'expires_at' => $f->expires_at->toIso8601String(),
                'items' => $f->products->map(fn ($p) => ['id' => $p->id, 'product_id' => $p->id, 'flash_sale_id' => $f->id, 'product' => Present::product($p)])->values(),
            ]);
    }

    public function frequent(Request $r)
    {
        $id = (int) $r->query('id', $r->query('product_id'));
        $orders = Order::whereHas('products', fn ($q) => $q->where('product_id', $id))->latest('id')->limit(200)->pluck('id');
        $list = Present::productQuery(Product::active())->where('products.id', '!=', $id)
            ->whereHas('orderProducts', fn ($q) => $q->whereIn('order_id', $orders))->limit(10)->get();

        return ['products' => $list->map(fn ($p) => Present::product($p))];
    }

    public function productReviews(Request $r)
    {
        $id = (int) $r->query('id', $r->query('product_id'));
        $q = ProductReview::with('user')->has('user')->where('product_id', $id)->latest();

        return Present::page($q->paginate(self::PER_PAGE), fn ($x) => $this->productReview($x));
    }

    public function productReviewSummary(Request $r)
    {
        $id = (int) $r->query('id', $r->query('product_id'));
        $counts = ProductReview::where('product_id', $id)->selectRaw('rating, count(*) c')->groupBy('rating')->pluck('c', 'rating');
        $total = max(1, $counts->sum());

        return [
            'latest_reviews' => ProductReview::with('user')->has('user')->where('product_id', $id)->latest()->limit(3)->get()->map(fn ($x) => $this->productReview($x)),
            'rating_summary' => collect([5, 4, 3, 2, 1])->map(fn ($s) => ['rate' => $s, 'count' => (int) ($counts[$s] ?? 0), 'percentage' => round(($counts[$s] ?? 0) / $total * 100, 1)]),
        ];
    }

    public function reviewProduct(Request $r)
    {
        $d = $r->validate(['product_id' => 'required|integer', 'order_id' => 'required|integer', 'rating' => 'required|numeric|between:1,5', 'review' => 'nullable|string|max:1000']);
        $order = Order::where('user_id', $r->user()->id)->where('status', 'delivered')->whereHas('products', fn ($q) => $q->where('product_id', $d['product_id']))->find($d['order_id']);
        abort_unless($order, 400, 'You can only review products you received');
        ProductReview::updateOrCreate(['user_id' => $r->user()->id, 'order_id' => $order->id, 'product_id' => $d['product_id']], ['rating' => (int) round($d['rating']), 'review' => $d['review'] ?? '']);

        return $this->ok('Thank you for your review');
    }

    public function favourites(Request $r)
    {
        return Favourite::where('user_id', $r->user()->id)->whereHas('product', fn ($p) => $p->active())
            ->with(['product' => fn ($p) => Present::productQuery($p->getQuery())])->latest()->get()
            ->map(fn ($f) => ['id' => $f->id, 'product' => Present::product($f->product)]);
    }

    public function addFavourite(Request $r)
    {
        $d = $r->validate(['product_id' => 'required|exists:products,id']);
        Favourite::firstOrCreate(['user_id' => $r->user()->id, 'product_id' => $d['product_id']]);

        return $this->ok('Added to favourites');
    }

    public function removeFavourite(int $id, Request $r)
    {
        Favourite::where('user_id', $r->user()->id)->where('product_id', $id)->delete();

        return $this->ok('Removed from favourites');
    }

    public function coupons(Request $r)
    {
        $q = Coupon::with('vendor.vendorType')->where('is_active', true)->whereDate('expires_on', '>=', today())
            ->when($r->query('vendor_type_id'), fn ($q, $id) => $q->where(fn ($w) => $w->where('vendor_type_id', $id)->orWhereNull('vendor_type_id')))->latest();

        return Present::page($q->paginate(self::PER_PAGE), fn ($c) => Present::coupon($c, $this->maybeUser()));
    }

    public function couponByCode(string $code)
    {
        $c = Coupon::with('vendor.vendorType')->where('is_active', true)->where('code', $code)->first();
        abort_unless($c, 400, 'Coupon not found');

        return Present::coupon($c, $this->maybeUser());
    }

    public function couponDetails(int $id)
    {
        return Present::coupon(Coupon::with('vendor.vendorType')->where('is_active', true)->findOrFail($id), $this->maybeUser());
    }

    private function productReview(ProductReview $x): array
    {
        return $x->only(['id', 'product_id', 'order_id', 'user_id', 'rating']) + ['review' => (string) $x->review, 'photo' => Present::image($x->user->photo), 'user' => Present::publicUser($x->user)] + Present::dates($x);
    }

    private function vendorList(Request $r): Builder
    {
        $q = Vendor::active();
        if (is_numeric($r->query('latitude')) && is_numeric($r->query('longitude'))) {
            $q->withDistance((float) $r->query('latitude'), (float) $r->query('longitude'));
        }

        return Present::vendorQuery($q)
            ->when($r->query('vendor_type_id'), fn ($q, $id) => $q->where('vendor_type_id', $id))
            ->when($r->query('keyword'), fn ($q, $k) => $q->where('name', 'like', "%{$k}%"));
    }

    private function productList(Request $r): Builder
    {
        return Present::productQuery(Product::active())
            ->when($r->query('vendor_type_id'), fn ($q, $id) => $q->whereHas('vendor', fn ($v) => $v->where('vendor_type_id', $id)))
            ->when($r->query('vendor_id'), fn ($q, $id) => $q->where('vendor_id', $id))
            ->when($r->query('category_id'), fn ($q, $id) => $q->where('category_id', $id))
            ->when($r->query('sub_category_id', $r->query('subcategory_id')), fn ($q, $id) => $q->where('subcategory_id', $id))
            ->when($r->query('menu_id'), fn ($q, $id) => $q->whereHas('menus', fn ($m) => $m->where('menus.id', $id)))
            ->when($r->query('featured'), fn ($q) => $q->where('featured', true))
            ->when($r->query('keyword'), fn ($q, $k) => $q->where('name', 'like', "%{$k}%"))
            ->when(is_numeric($r->query('min_price')), fn ($q) => $q->where('price', '>=', $r->query('min_price')))
            ->when(is_numeric($r->query('max_price')), fn ($q) => $q->where('price', '<=', $r->query('max_price')))
            ->when($r->query('tags'), fn ($q, $t) => $q->whereHas('tags', fn ($x) => $x->whereIn('tags.id', (array) $t)));
    }

    private function serviceList(Request $r): Builder
    {
        return $this->sort(Present::serviceQuery(Service::active())
            ->when($r->query('vendor_type_id'), fn ($q, $id) => $q->whereHas('vendor', fn ($v) => $v->where('vendor_type_id', $id)))
            ->when($r->query('vendor_id'), fn ($q, $id) => $q->where('vendor_id', $id))
            ->when($r->query('category_id'), fn ($q, $id) => $q->where('category_id', $id))
            ->when($r->query('sub_category_id', $r->query('subcategory_id')), fn ($q, $id) => $q->where('subcategory_id', $id))
            ->when($r->query('keyword'), fn ($q, $k) => $q->where('name', 'like', "%{$k}%"))
            ->when(is_numeric($r->query('min_price')), fn ($q) => $q->where('price', '>=', $r->query('min_price')))
            ->when(is_numeric($r->query('max_price')), fn ($q) => $q->where('price', '<=', $r->query('max_price'))), $r);
    }

    private function sort(Builder $q, Request $r): Builder
    {
        return match (strtolower((string) $r->query('sort'))) {
            'asc', 'low', 'price_asc' => $q->orderBy('price')->orderBy('id'),
            'desc', 'high', 'price_desc' => $q->orderByDesc('price')->orderBy('id'),
            default => $q->orderBy('id'),
        };
    }
}
