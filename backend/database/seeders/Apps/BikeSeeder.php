<?php

namespace Database\Seeders\Apps;

use App\Models\BikeBike;
use App\Models\User;
use Database\Seeders\Art;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;

/** Demo bikes of the driver account; the customer account can rent them. */
class BikeSeeder extends Seeder
{
    public function run(): void
    {
        $owner = User::where('email', 'driver@gmail.com')->first();
        if (! $owner || BikeBike::exists()) {
            return;
        }
        foreach ([
            ['Road bike', 'R1', 'Road', 'Blue', 8, 'bike-road'], ['City bike', 'C2', 'City', 'Green', 6, 'bike-city'], ['Mountain bike', 'M3', 'Mountain', 'Brown', 10, 'bike-mountain'],
            ['Electric bike', 'E4', 'Electric', 'Purple', 15, 'bike-electric'], ['Motorbike 125', 'MB125', 'Motorbike', 'Red', 20, 'bike-motor'],
        ] as $i => [$name, $model, $type, $color, $price, $art]) {
            Storage::disk('public')->put($path = 'bikes/demo/'.Art::name($art), Art::read($art));
            BikeBike::create([
                'owner_id' => $owner->id, 'name' => $name, 'model' => $model, 'type' => $type, 'seats' => $type === 'Motorbike' ? 2 : 1, 'color' => $color, 'buy_date' => '2026-01-15',
                'details' => 'Demo bike. Change it in the admin panel.', 'number' => 'DEMO-'.($i + 1), 'rent_price' => $price, 'owner_name' => $owner->name, 'photo' => $path,
            ]);
        }
    }
}
