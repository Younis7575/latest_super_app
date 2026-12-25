<?php

use App\Http\Controllers\Api\Apps\BettingController as Betting;
use App\Http\Middleware\BettingErrors;
use Illuminate\Support\Facades\Route;

// Paths: lib/betting/utils/constants.dart
Route::middleware(BettingErrors::class)->group(function () {
    Route::get('index', [Betting::class, 'home']);
    Route::get('news', [Betting::class, 'news']);
    Route::get('category/{slug}', [Betting::class, 'category']);

    Route::middleware(['auth:sanctum', 'active'])->group(function () {
        // The number in the address is ignored: you only see yourself.
        Route::get('profile-setting/{user}', [Betting::class, 'profile'])->whereNumber('user');
        Route::get('bet-log/{user?}', [Betting::class, 'bets'])->whereNumber('user');
        Route::post('prediction', [Betting::class, 'place'])->middleware('throttle:30,1');
    });
});
