<?php

use App\Http\Controllers\Api\Apps\BankingController as Banking;
use Illuminate\Support\Facades\Route;

// The app always asks for number 12; the answer is about the signed-in user.
Route::middleware(['auth:sanctum', 'active'])->group(function () {
    Route::get('transfer/get/{any}', [Banking::class, 'transfers'])->whereNumber('any');
    Route::get('deposit/get/{any}', [Banking::class, 'requests'])->whereNumber('any')->defaults('type', 'deposit');
    // Spelled the way the app calls it.
    Route::get('withdrawels/get/{any}', [Banking::class, 'requests'])->whereNumber('any')->defaults('type', 'withdrawal');

    Route::middleware('throttle:10,1')->group(function () {
        Route::post('banking/deposits', [Banking::class, 'store'])->defaults('type', 'deposit');
        Route::post('banking/withdrawals', [Banking::class, 'store'])->defaults('type', 'withdrawal');
    });
});
