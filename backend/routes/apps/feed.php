<?php

use App\Http\Controllers\Api\Apps\FeedController;
use Illuminate\Support\Facades\Route;

Route::prefix('feed/{app}/posts')->whereIn('app', ['twitter', 'instagram', 'reddit'])->group(function () {
    Route::get('/', [FeedController::class, 'index']);
    Route::middleware(['auth:sanctum', 'active', 'throttle:60,1'])->group(function () {
        Route::post('/', [FeedController::class, 'store']);
        Route::put('{id}', [FeedController::class, 'update'])->whereNumber('id');
        Route::delete('{id}', [FeedController::class, 'destroy'])->whereNumber('id');
    });
});
