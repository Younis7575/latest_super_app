<?php

use App\Http\Controllers\Api\Apps\ZoomController;
use Illuminate\Support\Facades\Route;

Route::post('zoom/meetings', [ZoomController::class, 'store'])->middleware(['auth:sanctum', 'active', 'throttle:10,1']);
