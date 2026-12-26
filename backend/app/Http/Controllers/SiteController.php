<?php

namespace App\Http\Controllers;

use App\Models\ConLawyer;
use App\Models\DocDoctor;
use App\Models\Ebook;
use App\Models\Faq;
use App\Models\HubApp;
use App\Models\Movie;
use App\Models\Page;
use App\Models\Product;
use App\Models\ProductReview;
use App\Models\Service;
use App\Models\Vendor;
use App\Models\VendorType;
use App\Support\Present;
use App\Support\Site;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;

/** The public website: everything a visitor can look at without an account. All of it comes from the same tables as the app. */
class SiteController extends Controller
{
    public function home()
    {
        return view('site.home', [
            'types' => $this->types(),
            'shops' => Present::vendorQuery(Vendor::active())->whereHas('vendorType', fn ($q) => $q->whereIn('slug', Site::ORDER_HERE))
                ->orderByDesc('featured')->orderByDesc('reviews_avg_rating')->orderBy('id')->limit(8)->get(),
            'products' => Product::active()->with('vendor')->orderByDesc('featured')->orderByRaw('crc32(concat(products.id, ?))', [now()->toDateString()])->limit(10)->get(),
            'services' => Service::active()->with('vendor')->orderByRaw('crc32(concat(services.id, ?))', [now()->toDateString()])->limit(5)->get(),
        ]);
    }

    public function shops(Request $r)
    {
        $types = $this->types()->whereIn('slug', Site::ORDER_HERE)->values();
        $type = $types->firstWhere('slug', $r->query('type'));

        return view('site.shops', [
            'types' => $types, 'type' => $type,
            'shops' => Present::vendorQuery(Vendor::active())->whereIn('vendor_type_id', $type ? [$type->id] : $types->pluck('id'))
                ->orderByDesc('is_open')->orderByDesc('featured')->orderBy('name')->paginate(24)->withQueryString(),
        ]);
    }

    public function app(string $slug, Request $r)
    {
        $type = VendorType::where('is_active', true)->where('slug', $slug)->firstOrFail();
        $here = in_array($slug, Site::ORDER_HERE, true);
        $shops = $here ? Present::vendorQuery(Vendor::active())->where('vendor_type_id', $type->id)->orderByDesc('is_open')->orderByDesc('featured')->orderBy('name')->get() : collect();
        $in = fn ($q) => $q->where('vendor_type_id', $type->id);

        return view('site.app', [
            'type' => $type, 'here' => $here, 'shops' => $shops,
            'products' => $here ? Product::active()->with('vendor')->whereHas('vendor', $in)->orderByDesc('featured')->orderBy('id')->paginate(20) : null,
            'services' => $here ? Service::active()->with('vendor')->whereHas('vendor', $in)->orderBy('id')->limit(60)->get() : collect(),
            'cards' => $here ? collect() : $this->cards($type),
            'more' => $this->types()->where('id', '!=', $type->id)->shuffle(crc32($slug))->take(6),
        ]);
    }

    /** What an app that works only on the phone has inside, to look at. */
    private function cards(VendorType $type): Collection
    {
        if ($type->slug === 'doctor') {
            return DocDoctor::open()->with('user', 'speciality')->limit(24)->get()->map(fn ($d) => [
                'title' => $d->user->name, 'text' => $d->speciality?->name, 'photo' => Present::image($d->photo()), 'price' => $d->fee, 'per' => 'a visit',
            ]);
        }
        if ($type->slug === 'consulting') {
            return ConLawyer::open()->with('user', 'categories')->orderByDesc('is_featured')->limit(24)->get()->map(fn ($l) => [
                'title' => $l->name(), 'text' => $l->categories->pluck('name')->take(2)->implode(', '), 'photo' => Present::image($l->image ?: $l->user->photo), 'price' => null, 'per' => null,
            ]);
        }
        if ($type->slug === 'ticket') {
            return Movie::with('category')->where('is_active', true)->latest('id')->limit(24)->get()->map(fn ($m) => ['title' => $m->name, 'text' => $m->category?->name, 'photo' => Present::image($m->image), 'price' => null, 'per' => null]);
        }
        if ($type->slug === 'ebook') {
            return Ebook::where('is_active', true)->latest('id')->limit(24)->get()->map(fn ($b) => ['title' => $b->name, 'text' => $b->author_name, 'photo' => Present::image($b->poster), 'price' => null, 'per' => null]);
        }
        $hub = HubApp::where('vendor_type_id', $type->id)->first();

        return $hub ? \App\Models\HubItem::where('hub_app_id', $hub->id)->where('is_active', true)->where('status', 'open')->orderByDesc('featured')->orderBy('sort')->orderBy('id')->limit(24)->get()
            ->map(fn ($i) => ['title' => $i->title, 'text' => $i->subtitle, 'photo' => Present::image($i->photo), 'price' => $i->price, 'per' => $hub->kind === 'auction' ? 'current price' : $i->unit]) : collect();
    }

    public function shop(int $id, Request $r)
    {
        $shop = Present::vendorQuery(Vendor::active())->whereHas('vendorType', fn ($q) => $q->whereIn('slug', Site::ORDER_HERE))->findOrFail($id);
        $items = Product::active()->with('vendor', 'category')->where('vendor_id', $id);
        $groups = (clone $items)->get(['id', 'category_id', 'vendor_id'])->pluck('category')->filter()->unique('id')->sortBy('name')->values();
        $group = $groups->firstWhere('id', $r->integer('category'));

        return view('site.shop', [
            'shop' => $shop, 'groups' => $groups, 'group' => $group,
            'products' => $items->when($group, fn ($q) => $q->where('category_id', $group->id))->orderByDesc('featured')->orderBy('id')->paginate(24)->withQueryString(),
            'services' => Service::active()->with('vendor')->where('vendor_id', $id)->orderBy('id')->get(),
            'reviews' => $shop->reviews()->with('user')->whereHas('user')->where('review', '!=', '')->latest()->limit(6)->get(),
        ]);
    }

    public function product(int $id)
    {
        $p = Product::active()->with(['vendor.vendorType', 'category', 'optionGroups' => fn ($q) => $q->where('is_active', true), 'optionGroups.options'])
            ->withAvg('reviews', 'rating')->withCount('reviews')->findOrFail($id);

        return view('site.product', [
            'item' => $p, 'groups' => $p->optionGroups,
            'reviews' => ProductReview::with('user')->whereHas('user')->where('product_id', $id)->latest()->limit(6)->get(),
            'more' => Product::active()->with('vendor')->where('vendor_id', $p->vendor_id)->where('id', '!=', $id)->orderByRaw('category_id = ? desc', [$p->category_id])->limit(5)->get(),
        ]);
    }

    public function search(Request $r)
    {
        $q = trim(mb_substr((string) $r->query('q'), 0, 80));
        $like = Site::like($q);
        $none = $q === '';

        return view('site.search', [
            'q' => $q,
            'apps' => $none ? collect() : VendorType::where('is_active', true)->where('name', 'like', $like)->orderBy('sort')->limit(12)->get(),
            'shops' => $none ? collect() : Present::vendorQuery(Vendor::active())->whereHas('vendorType', fn ($t) => $t->whereIn('slug', Site::ORDER_HERE))->where('name', 'like', $like)->limit(8)->get(),
            'products' => $none ? collect() : Product::active()->with('vendor')->where('name', 'like', $like)->limit(20)->get(),
            'services' => $none ? collect() : Service::active()->with('vendor')->where('name', 'like', $like)->limit(10)->get(),
        ]);
    }

    /** The app opens the same pages in its web view ("bare": without the menu of the website). */
    public function page(string $slug, bool $bare = false)
    {
        return view('page', ['page' => Page::where('slug', $slug)->firstOrFail(), 'bare' => $bare, 'form' => in_array($slug, ['contact', 'support'], true)]);
    }

    public function faq()
    {
        return view('site.faq', ['faqs' => Faq::where('is_active', true)->where('type', 'customer')->orderBy('id')->get()]);
    }

    private function types(): Collection
    {
        return VendorType::where('is_active', true)->orderBy('sort')->orderBy('id')->get();
    }
}
