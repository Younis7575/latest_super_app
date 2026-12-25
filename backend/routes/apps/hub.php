<?php

use App\Http\Controllers\Api\Apps\HubController;
use App\Http\Controllers\Api\Apps\HubPersonalController;
use Illuminate\Support\Facades\Route;

Route::prefix('hub/{slug}')->whereNumber('id')->group(function () {
    Route::controller(HubController::class)->group(function () {
        Route::get('/', 'show');
        Route::get('items', 'index');
        Route::get('items/{id}', 'itemPage');
        Route::get('items/{id}/slots', 'slots');
        Route::post('quote', 'quote');
        Route::middleware(['auth:sanctum', 'active'])->group(function () {
            Route::post('join', 'join');
            Route::post('items', 'store');
            Route::post('items/{id}', 'update');
            Route::delete('items/{id}', 'destroy');
            Route::post('items/{id}/save', 'save');
            Route::post('items/{id}/review', 'review');
            Route::get('orders', 'orders');
            Route::post('orders', 'order')->middleware('throttle:60,1');
            Route::post('orders/{id}', 'move');
            Route::get('files/{id}', 'file');
            Route::get('money', 'money');
        });
    });
    Route::controller(HubPersonalController::class)->group(function () {
        Route::get('items/{id}/scores', 'scores');
        Route::middleware(['auth:sanctum', 'active'])->group(function () {
            Route::get('kept', 'kept');
            Route::post('kept', 'keepNew');
            Route::post('kept/{id}', 'keepChange');
            Route::delete('kept/{id}', 'keepDelete');
            Route::post('kept/{id}/money', 'goal');
            Route::post('lessons/{id}', 'lesson');
            Route::get('find', 'find')->middleware('throttle:20,1');
            Route::get('chats', 'chats');
            Route::get('chats/{id}', 'chat');
            Route::post('chats/{id}', 'say')->middleware('throttle:60,1');
            Route::get('calls', 'calls');
            Route::post('calls', 'call')->middleware('throttle:10,1');
            Route::get('calls/{id}', 'callState');
            Route::post('calls/{id}/answer', 'callAnswer');
            Route::post('calls/{id}/end', 'callEnd');
            Route::post('items/{id}/ask', 'ai')->middleware('throttle:15,1');
            Route::post('translate', 'translate')->middleware('throttle:20,1');
        });
    });
});
