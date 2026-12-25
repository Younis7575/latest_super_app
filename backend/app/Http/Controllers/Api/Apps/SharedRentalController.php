<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

/** Bike and Carlink post different forms to the same two addresses; the fields tell them apart. */
class SharedRentalController extends Controller
{
    public function rent(Request $r, BikeController $bikes, CarRentalController $cars)
    {
        if ($r->has('car_id')) {
            return $cars->callAction('book', [$r]);
        }
        $bikes->signedIn();

        return $bikes->rent($r);
    }

    public function add(Request $r, BikeController $bikes, CarRentalController $cars)
    {
        if ($r->has('car_title')) {
            return $cars->callAction('saveCar', [$r]);
        }
        $bikes->signedIn();

        return $bikes->store($r);
    }
}
