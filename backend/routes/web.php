<?php

use App\Http\Controllers\Api\AccountController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\SettingsController;
use App\Http\Controllers\SiteController;
use App\Http\Controllers\SiteOrderController;
use App\Models;
use App\Models\PartnerDocument;
use App\Support\Present;
use App\Support\Site;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;

// Picture addresses of single mini apps. They come first: the general picture route below answers 404 for folders it does not know.
foreach (glob(__DIR__.'/apps-web-*.php') as $file) {
    require $file;
}

// ---- the website ----

Route::controller(SiteController::class)->group(function () {
    Route::get('/', 'home')->name('home');
    Route::get('shops', 'shops');
    Route::get('shops/{id}', 'shop')->whereNumber('id');
    Route::get('apps/{slug}', 'app')->where('slug', '[a-z0-9_]+');
    Route::get('products/{id}', 'product')->whereNumber('id');
    Route::get('search', 'search');
    Route::get('faq', 'faq');
    foreach (['privacy', 'terms', 'contact', 'support', 'about'] as $slug) {
        Route::get($slug, 'page')->defaults('slug', $slug);
    }
    // The app opens these in its web view.
    foreach (['privacy/policy' => 'privacy', 'pages/terms' => 'terms', 'pages/contact' => 'contact', 'support/chat' => 'support'] as $path => $slug) {
        Route::get($path, 'page')->defaults('slug', $slug)->defaults('bare', true);
    }
});
Route::post('contact', [SettingsController::class, 'contact'])->middleware('throttle:5,1');

Route::controller(SiteOrderController::class)->group(function () {
    Route::get('services/{id}', 'service')->whereNumber('id');
    Route::get('cart', 'cart');
    Route::post('cart', 'add');
    Route::put('cart', 'change');
    Route::post('logout', 'logout');

    Route::middleware('guest:site')->group(function () {
        Route::view('login', 'site.login')->name('login');
        Route::view('signup', 'site.signup');
        Route::post('login', 'login')->middleware('throttle:auth');
        Route::post('signup', 'signUp')->middleware('throttle:auth');
    });

    Route::middleware(['auth:site', 'active'])->group(function () {
        Route::get('account', 'account');
        Route::get('checkout/{shop}', 'checkout')->whereNumber('shop');
        Route::post('checkout/{shop}/summary', 'summary')->whereNumber('shop');
        Route::post('checkout/{shop}', 'place')->whereNumber('shop')->name('site.place');
        Route::post('services/{id}/summary', 'serviceSummary')->whereNumber('id');
        Route::post('services/{id}', 'book')->whereNumber('id')->name('site.book');
        Route::get('orders', 'orders');
        Route::get('orders/{id}', 'showOrder')->whereNumber('id');
        Route::post('orders/{id}/cancel', 'cancel')->whereNumber('id');
        // The app's own code, behind the sign-in of the website.
        Route::put('account', [AuthController::class, 'updateProfile']);
        Route::post('account/addresses', [AccountController::class, 'saveAddress']);
        Route::delete('account/addresses/{id}', [AccountController::class, 'deleteAddress'])->whereNumber('id');
    });
});

// Driver and vendor sign-up: the app opens /register#driver and /register#vendor. Posts to the API.
Route::get('register', fn () => view('register', [
    'vendorTypes' => Models\VendorType::where('is_active', true)->whereIn('slug', ['commerce', 'food', 'grocery', 'pharmacy', 'booking', 'service', 'parcel'])->orderBy('sort')->get(),
    'vehicleTypes' => Models\VehicleType::where('is_active', true)->get(),
    'carModels' => Models\CarModel::with('carMake')->get(),
]));

// Shared links to a product, shop or service.
Route::get('preview/share/{type}/{id}', function (string $type, int $id) {
    $item = ['product' => Models\Product::class, 'vendor' => Models\Vendor::class, 'service' => Models\Service::class][$type]::where('is_active', true)->findOrFail($id);
    $photo = $item->logo ?? collect($item->photos ?? [])->first();

    $shop = $type === 'vendor' ? $item : $item->vendor;
    $link = in_array($shop->vendorType->slug, Site::ORDER_HERE, true) ? url(['product' => 'products', 'vendor' => 'shops', 'service' => 'services'][$type]."/{$id}") : null;

    return view('share', ['link' => $link, 'item' => $item, 'photo' => is_string($photo) ? Present::image($photo) : null]);
})->whereIn('type', ['product', 'vendor', 'service'])->whereNumber('id');

// "Pay" on an order opens this. There is no card provider until the owner adds one.
Route::view('stripe', 'pay');

// Identity papers sit on the private disk; only a signed-in admin may open them.
Route::get('admin-files/documents/{document}', function (PartnerDocument $document) {
    abort_unless(auth()->user()->role === 'admin' && auth()->user()->is_active, 403);

    return Storage::disk('local')->response($document->path);
})->middleware('auth')->name('admin.document');

// The app builds these picture addresses itself: assets/uploads/<folder>/<file name>.
Route::get('assets/uploads/{folder}/{file}', function (string $folder, string $file) {
    $dir = ['social_posts' => 'social', 'reals_posts' => 'social', 'stories_posts' => 'social', 'movies' => 'movies', 'ebooks/poster' => 'ebooks', 'doctor' => 'doctor', 'lawyer/image' => 'lawyer-image'][trim($folder, '/')] ?? abort(404);
    $disk = Storage::disk('public');

    return $disk->exists("{$dir}/{$file}") ? $disk->response("{$dir}/{$file}", headers: ['Cache-Control' => 'public, max-age=86400']) : response()->file(public_path('img/placeholder.png'));
})->where(['folder' => '[a-z_/]+', 'file' => '[A-Za-z0-9_-]+(\.[A-Za-z0-9]+)?']);
