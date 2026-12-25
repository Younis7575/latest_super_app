<?php

use App\Http\Controllers\Api\Apps\InteriorController;
use Illuminate\Support\Facades\Route;

Route::get('interior/home', [InteriorController::class, 'home']);
