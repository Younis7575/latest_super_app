<?php

use App\Http\Controllers\Api\Apps\FundraisingController as Fundraising;
use Illuminate\Support\Facades\Route;

// Paths: lib/fundraising/backend/services/api_endpoint.dart
Route::get('dashboard', [Fundraising::class, 'dashboard']);
Route::get('campaigns', [Fundraising::class, 'campaigns']);
Route::get('campaign/details', [Fundraising::class, 'campaign']);
Route::get('events', [Fundraising::class, 'events']);
Route::get('event/details', [Fundraising::class, 'event']);

Route::middleware(['plain-json', 'auth:sanctum', 'active'])->group(function () {
    Route::post('campaign/donation/submit', [Fundraising::class, 'donate'])->middleware('throttle:20,1');
    // The number in the address is ignored: you only see your own donations.
    Route::get('campaign/donation/history/{user?}', [Fundraising::class, 'history']);
});
