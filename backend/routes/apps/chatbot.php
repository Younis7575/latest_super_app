<?php

use App\Http\Controllers\Api\Apps\ChatbotController;
use Illuminate\Support\Facades\Route;

// Every answer costs money, so only signed-in users and not too fast.
Route::post('chatbot', [ChatbotController::class, 'store'])->middleware(['auth:sanctum', 'active', 'throttle:15,1']);
