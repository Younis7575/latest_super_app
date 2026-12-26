<?php

use App\Http\Controllers\Api\AccountController as Account;
use App\Http\Controllers\Api\AuthController as Auth;
use App\Http\Controllers\Api\LiveController as Live;
use App\Http\Controllers\Api\CatalogController as Catalog;
use App\Http\Controllers\Api\GeoController as Geo;
use App\Http\Controllers\Api\MediaController as Media;
use App\Http\Controllers\Api\OrderController as Orders;
use App\Http\Controllers\Api\PartnerController as Partner;
use App\Http\Controllers\Api\SettingsController as Settings;
use App\Http\Controllers\Api\SocialController as Social;
use App\Http\Controllers\Api\StreamingController as Streaming;
use App\Http\Controllers\Api\TaxiController as Taxi;
use Illuminate\Support\Facades\Route;

// Paths and response shapes follow the Flutter app: lib/constants/{api,driver_api,vendor_api}.dart

Route::get('app/settings', [Settings::class, 'settings']);
Route::get('app/onboarding', [Settings::class, 'onboarding']);
Route::get('app/faqs', [Settings::class, 'faqs']);
Route::get('vendor/types', [Settings::class, 'vendorTypes']);
Route::get('vehicle/types', [Settings::class, 'vehicleTypes']);
Route::get('partner/vehicle/types', [Settings::class, 'vehicleTypes']);
Route::get('partner/car/makes', [Settings::class, 'carMakes']);
Route::get('partner/car/models', [Settings::class, 'carModels']);
// "Contact Us" of the lawyer's screens and of the website. Signed in or not.
Route::post('contactus', [Settings::class, 'contact'])->middleware('throttle:5,1');
Route::get('cancellation/reasons', [Settings::class, 'cancellationReasons']);

Route::middleware('throttle:auth')->group(function () {
    Route::post('login', [Auth::class, 'login']);
    Route::post('login/qrcode', [Auth::class, 'qrLogin']);
    Route::post('register', [Auth::class, 'register']);
    Route::post('driver/register', [Auth::class, 'registerDriver']);
    Route::post('vendor/register', [Auth::class, 'registerVendor']);
    Route::post('doctorregister', [Auth::class, 'registerDoctor']);
    Route::post('lawyers/register', [Auth::class, 'registerLawyer']);
    Route::post('savetoken', [Auth::class, 'saveToken']);
    Route::get('verify/phone', [Auth::class, 'verifyPhone']);
    Route::post('otp/send', [Auth::class, 'sendOtp'])->middleware('throttle:otp');
    Route::post('otp/verify', [Auth::class, 'verifyOtp']);
    Route::post('social/login', [Auth::class, 'social']);
    Route::post('password/reset/init', [Auth::class, 'resetPassword']);
});

Route::get('banners', [Catalog::class, 'banners']);
Route::get('categories', [Catalog::class, 'categories']);
Route::get('vendors', [Catalog::class, 'vendors']);
Route::get('vendors/{id}', [Catalog::class, 'vendor'])->whereNumber('id');
Route::get('vendor/reviews', [Catalog::class, 'vendorReviews']);
Route::get('products', [Catalog::class, 'products']);
Route::get('products/{id}', [Catalog::class, 'product'])->whereNumber('id');
Route::get('product/frequent', [Catalog::class, 'frequent']);
Route::get('product/reviews', [Catalog::class, 'productReviews']);
Route::get('product/review/summary', [Catalog::class, 'productReviewSummary']);
Route::get('services', [Catalog::class, 'services']);
Route::get('services/{id}', [Catalog::class, 'service'])->whereNumber('id');
Route::get('search', [Catalog::class, 'search']);
Route::get('search/data', [Catalog::class, 'searchData']);
Route::get('tags', [Catalog::class, 'tags']);
Route::get('flash/sales', [Catalog::class, 'flashSales']);
Route::get('coupons', [Catalog::class, 'coupons']);
Route::get('coupons/details/{id}', [Catalog::class, 'couponDetails'])->whereNumber('id');
Route::get('coupons/{code}', [Catalog::class, 'couponByCode']);
Route::get('payment/methods', [Account::class, 'paymentMethods']);
Route::get('package/types', [Account::class, 'packageTypes']);
Route::get('vehicle/types/pricing', [Taxi::class, 'pricing']);
Route::get('taxi/location/available', [Taxi::class, 'available']);

Route::middleware('throttle:60,1')->group(function () {
    Route::get('geocoder/forward', [Geo::class, 'forward']);
    Route::get('geocoder/2/reserve', [Geo::class, 'reserve']);
    Route::get('geocoder/place/details', [Geo::class, 'details']);
    Route::get('geocoder/route', [Geo::class, 'route']);
    Route::get('geocoder/nearby', [Geo::class, 'nearby']);
    Route::get('external/redirect', [Geo::class, 'redirect']);
});

Route::middleware(['auth:sanctum', 'active'])->group(function () {
    Route::get('logout', [Auth::class, 'logout']);
    Route::get('my/profile', [Auth::class, 'me']);
    Route::put('profile/update', [Auth::class, 'updateProfile']);
    Route::put('profile/password/update', [Auth::class, 'updatePassword']);
    Route::delete('account/delete', [Auth::class, 'deleteAccount']);
    Route::post('device/token/sync', [Auth::class, 'syncToken']);

    Route::get('favourites', [Catalog::class, 'favourites']);
    Route::post('favourites', [Catalog::class, 'addFavourite']);
    Route::delete('favourites/{id}', [Catalog::class, 'removeFavourite'])->whereNumber('id');
    Route::post('product/reviews', [Catalog::class, 'reviewProduct']);

    Route::get('delivery/addresses', [Account::class, 'addresses']);
    Route::post('delivery/addresses', [Account::class, 'saveAddress']);
    Route::match(['put', 'patch'], 'delivery/addresses/{id}', [Account::class, 'saveAddress'])->whereNumber('id');
    Route::delete('delivery/addresses/{id}', [Account::class, 'deleteAddress'])->whereNumber('id');

    Route::get('wallet/balance', [Account::class, 'balance']);
    Route::post('wallet/topup', [Account::class, 'topup']);
    Route::get('wallet/transactions', [Account::class, 'transactions']);
    Route::get('wallet/my/address', [Account::class, 'walletAddress']);
    Route::get('wallet/address/search', [Account::class, 'searchWallet'])->middleware('throttle:20,1');
    Route::post('wallet/address/transfer', [Account::class, 'transfer'])->middleware('throttle:20,1');
    Route::post('wallet/transfer', [Account::class, 'transfer'])->middleware('throttle:20,1');
    Route::get('loyalty/point/my', [Account::class, 'points']);
    Route::get('loyalty/point/my/report', [Account::class, 'pointReports']);
    Route::post('loyalty/point/my/withdraw', [Account::class, 'withdrawPoints']);
    Route::get('earning/user', [Account::class, 'earning']);
    Route::get('payment/accounts', [Account::class, 'paymentAccounts']);
    Route::post('payment/accounts', [Account::class, 'savePaymentAccount']);
    Route::match(['put', 'patch'], 'payment/accounts/{id}', [Account::class, 'savePaymentAccount'])->whereNumber('id');
    Route::post('payouts/request', [Account::class, 'requestPayout']);
    Route::post('chat/notification', [Account::class, 'chat']);
    Route::get('chat/messages', [Live::class, 'messages']);
    Route::post('chat/messages', [Live::class, 'send'])->middleware('throttle:60,1');
    Route::get('live/order/{code}', [Live::class, 'order']);
    Route::get('live/driver/{id}', [Live::class, 'driver'])->whereNumber('id');

    Route::get('orders', [Orders::class, 'index']);
    Route::post('orders', [Orders::class, 'store']);
    Route::get('orders/{id}', [Orders::class, 'show'])->whereNumber('id');
    Route::match(['put', 'patch'], 'orders/{id}', [Orders::class, 'update'])->whereNumber('id');
    Route::post('track/order', [Orders::class, 'track']);
    Route::post('general/order/summary', [Orders::class, 'summary']);
    Route::get('general/order/delivery/fee/summary', [Orders::class, 'deliveryFee']);
    Route::post('service/order/summary', [Orders::class, 'serviceSummary']);
    Route::get('package/order/summary', [Orders::class, 'packageSummary']);
    Route::post('package/order/vendors', [Orders::class, 'packageVendors']);
    Route::post('package/order/stop/verify/{id}', [Orders::class, 'verifyStop'])->whereNumber('id');
    Route::post('rating', [Orders::class, 'rate']);

    Route::post('taxi/book/order', [Taxi::class, 'book']);
    Route::get('taxi/current/order', [Taxi::class, 'currentRide']);
    Route::get('taxi/order/cancel/{id}', [Taxi::class, 'cancel'])->whereNumber('id');
    Route::get('taxi/driver/info/{id}', [Taxi::class, 'driverInfo'])->whereNumber('id');
    Route::get('taxi/location/history', [Taxi::class, 'history']);

    Route::middleware('role:driver')->group(function () {
        // "asignment" is spelled the way the app calls it.
        Route::post('taxi/order/asignment/accept', [Taxi::class, 'accept']);
        Route::post('taxi/order/asignment/reject', [Taxi::class, 'reject']);
        Route::get('live/me', [Live::class, 'me']);
        Route::post('live/location', [Live::class, 'location']);
        Route::get('driver/vehicles', [Partner::class, 'vehicles']);
        Route::post('driver/vehicle/register', [Partner::class, 'addVehicle']);
        Route::post('driver/vehicle/{id}/activate', [Partner::class, 'activateVehicle'])->whereNumber('id');
        Route::post('driver/type/switch', [Partner::class, 'switchType']);
        Route::post('driver/document/request/submission', [Partner::class, 'documents']);
    });

    Route::middleware('role:manager')->group(function () {
        Route::get('vendor/{id}/details', [Partner::class, 'vendorDetails'])->whereNumber('id');
        Route::post('availability/vendor/{id}', [Partner::class, 'availability'])->whereNumber('id');
        Route::get('my/vendors', [Partner::class, 'myVendors']);
        Route::post('switch/vendor', [Partner::class, 'switchVendor']);
        Route::post('my/vendor/document/request/submission', [Partner::class, 'documents']);
        Route::get('users', [Partner::class, 'drivers']);
        Route::post('products', [Partner::class, 'saveProduct']);
        Route::match(['put', 'patch'], 'products/{id}', [Partner::class, 'saveProduct'])->whereNumber('id');
        Route::delete('products/{id}', [Partner::class, 'deleteProduct'])->whereNumber('id');
        Route::get('my/services', [Partner::class, 'services']);
        Route::post('my/services', [Partner::class, 'saveService']);
        Route::get('my/services/{id}', [Partner::class, 'showService'])->whereNumber('id');
        Route::match(['put', 'patch'], 'my/services/{id}', [Partner::class, 'saveService'])->whereNumber('id');
        Route::delete('my/services/{id}', [Partner::class, 'deleteService'])->whereNumber('id');
        Route::get('service/durations', [Partner::class, 'durations']);
        Route::get('vendor/package/pricing', [Partner::class, 'pricings']);
        Route::post('vendor/package/pricing', [Partner::class, 'savePricing']);
        Route::match(['put', 'patch'], 'vendor/package/pricing/{id}', [Partner::class, 'savePricing'])->whereNumber('id');
        Route::delete('vendor/package/pricing/{id}', [Partner::class, 'deletePricing'])->whereNumber('id');
    });
});

// Cinema tickets and e-books.
Route::get('getcategories/{type}', [Media::class, 'categories'])->whereNumber('type');
Route::get('movies', [Media::class, 'movies']);
Route::get('getmovies/{category}', [Media::class, 'movies'])->whereNumber('category');
Route::get('chairs', [Media::class, 'chairs']);
Route::get('ebooks/get', [Media::class, 'ebooks']);
Route::get('ebooks/categories/get/{category}', [Media::class, 'ebooks'])->whereNumber('category');
Route::middleware(['auth:sanctum', 'active'])->group(function () {
    Route::get('tickets', [Media::class, 'tickets']);
    Route::get('tickets/history/{user}', [Media::class, 'tickets']);
    Route::post('tickets', [Media::class, 'book']);
});

// Connectify and Hot or Not. Spelling (real = reel) follows the app.
Route::middleware('plain-json')->group(function () {
    Route::get('all_user_posts/get', [Social::class, 'feed']);
    Route::get('social_posts/get/{user}', [Social::class, 'posts'])->whereNumber('user');
    Route::get('real_posts/get/{user}', [Social::class, 'reels'])->whereNumber('user');
    Route::get('stories_posts/get/{user}', [Social::class, 'stories'])->whereNumber('user');
    Route::get('comments/get/{id}', [Social::class, 'comments'])->whereNumber('id');

    Route::middleware(['auth:sanctum', 'active'])->group(function () {
        foreach (['social' => Social::POST, 'real' => Social::REEL, 'stories' => Social::STORY] as $name => $type) {
            Route::post("{$name}_posts/store", [Social::class, 'store'])->defaults('type', $type);
            Route::match(['post', 'put'], "{$name}_posts/update/{id}", [Social::class, 'update'])->whereNumber('id');
        }
        foreach (['like_posts', 'like_reals', 'like_stories'] as $path) {
            Route::post("{$path}/store", [Social::class, 'like']);
        }
        foreach (['dislike_posts', 'unlike_reals', 'unlike_stories'] as $path) {
            Route::post("{$path}/store", [Social::class, 'unlike']);
        }
        foreach (['comment_posts', 'real_comment', 'stories_posts_comment'] as $path) {
            Route::post("{$path}/store", [Social::class, 'comment']);
        }
        Route::post('like_hotposts/store', [Social::class, 'vote'])->defaults('hot', true);
        Route::post('dislike_hotposts/store', [Social::class, 'vote'])->defaults('hot', false);
    });
});

// Movies and series.
foreach (['fetchHomePageData' => 'home', 'fetchCategoryList' => 'categories', 'fetchContentByCategory' => 'byCategory', 'fetchMoreLikeContent' => 'moreLike', 'searchContent' => 'search', 'fetchContentById' => 'show', 'viewContent' => 'view'] as $path => $action) {
    Route::post($path, [Streaming::class, $action]);
}
Route::middleware(['auth:sanctum', 'active'])->group(function () {
    Route::post('fetchSavedContent', [Streaming::class, 'saved']);
    Route::post('updateSavedContent', [Streaming::class, 'toggleSaved']);
});

// One file per remaining mini app (banking, fitness, doctor, ...).
foreach (glob(__DIR__.'/apps/*.php') as $file) {
    require $file;
}
