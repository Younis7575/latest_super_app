<?php

use App\Http\Controllers\Api\Apps\BikeController as Bikes;
use App\Http\Controllers\Api\Apps\SharedRentalController as Shared;
use Illuminate\Support\Facades\Route;

// The Bike app. Paths are spelled the way lib/Bike/controller calls them.
Route::get('cars_List', [Bikes::class, 'index']);
Route::post('Search_bikes_result', [Bikes::class, 'search']);
Route::get('single_bike_details_view/{id}', [Bikes::class, 'show'])->whereNumber('id');

// Carlink posts to these two as well.
Route::post('bike/rent', [Shared::class, 'rent']);
Route::post('rental/add-bike', [Shared::class, 'add']);

Route::middleware(['auth:sanctum', 'active'])->group(function () {
    Route::get('bike/rentedbyme/{user}', [Bikes::class, 'rented'])->whereNumber('user');
    Route::post('bike/favoriteOrRemove', [Bikes::class, 'toggleFavourite']);
    Route::get('user/{user}/favorites', [Bikes::class, 'favourites'])->whereNumber('user');
});
