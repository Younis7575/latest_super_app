<?php

namespace Database\Seeders\Apps;

use App\Models;
use App\Models\User;
use Database\Seeders\Art;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;

/** Demo data for Carlink and vehicle rental. The driver account owns the cars, the customer account can book them. */
class CarlinkSeeder extends Seeder
{
    public function run(): void
    {
        $owner = User::where('email', 'driver@gmail.com')->first();
        if (! $owner || Models\CarRentalCar::exists()) {
            return;
        }
        // Icons of the owner's dashboard and of "Pay at pick-up".
        foreach (['cr-car', 'cr-calendar', 'cr-done', 'cr-money', 'cr-payout', 'cr-limit', 'cr-pay'] as $icon) {
            $this->picture($icon);
        }
        $cities = $this->rows(Models\CarRentalCity::class, [['Lahore'], ['Karachi'], ['Islamabad']]);
        $types = $this->rows(Models\CarRentalType::class, [['Hatchback', 'cr-type-hatch'], ['SUV', 'cr-type-suv'], ['Electric', 'cr-type-electric']]);
        $brands = $this->rows(Models\CarRentalBrand::class, [['Demo Star', 'cr-brand-a'], ['Demo Bolt', 'cr-brand-b'], ['Demo Leaf', 'cr-brand-c']]);
        $facilities = $this->rows(Models\CarRentalFacility::class, [['Music', 'cr-music'], ['USB charger', 'cr-usb'], ['GPS', 'cr-gps'], ['Rear camera', 'cr-camera']]);
        $this->rows(Models\CarRentalBanner::class, [['Road trip', 'cr-ban-trip'], ['Weekend', 'cr-ban-weekend']]);
        Models\CarRentalCoupon::create([
            'code' => 'WELCOME5', 'title' => 'Welcome', 'subtitle' => 'On your first car', 'description' => 'Demo coupon. Once per customer.', 'image' => $this->picture('cr-coupon'),
            'min_amount' => 30, 'amount' => 5, 'expires_on' => now()->addYear(),
        ]);
        foreach ([
            ['City Hatch', 'cr-hatch', 0, 0, 0, 25, 40, false, 0, 85, true], ['Comfort Sedan', 'cr-sedan', 0, 1, 0, 35, 50, false, 4, 120, true], ['Family SUV', 'cr-suv', 1, 0, 1, 60, 80, false, 1, 170, true],
            ['Electric One', 'cr-electric', 2, 2, 0, 9, 14, true, 2, 150, false], ['Weekend SUV', 'cr-suv', 1, 1, 2, 55, 75, false, 1, 160, false],
        ] as $i => [$title, $art, $type, $brand, $city, $price, $driver, $hourly, $fuel, $hp, $featured]) {
            Models\CarRentalCar::create([
                'owner_id' => $owner->id, 'type_id' => $types[$type], 'brand_id' => $brands[$brand], 'city_id' => $cities[$city], 'title' => $title, 'number' => 'DEMO-10'.$i,
                'images' => [$this->picture($art), $this->picture('cr-inside')], 'gallery' => [$this->picture('cr-inside')], 'facility_ids' => array_slice($facilities, 0, 2 + $i % 3),
                'seats' => $type === 1 ? 7 : 5, 'is_automatic' => $i % 2 === 0, 'driver_name' => $owner->name, 'driver_mobile' => $owner->phone, 'price' => $price, 'price_with_driver' => $driver,
                'per_hour' => $hourly, 'min_hours' => $hourly ? 2 : 1, 'engine_hp' => $hp, 'fuel' => $fuel, 'total_km' => 12000 + $i * 3000, 'description' => 'Demo car. Change it in the admin panel.',
                'address' => ['Gulberg, Lahore', 'Clifton, Karachi', 'Blue Area, Islamabad'][$city], 'lat' => [31.5204, 24.8138, 33.7104][$city], 'lng' => [74.3587, 67.0300, 73.0561][$city], 'is_featured' => $featured,
            ]);
        }
    }

    /** @return array<int, int> ids */
    private function rows(string $model, array $rows): array
    {
        return array_map(fn ($x) => $model::create(['title' => $x[0]] + (isset($x[1]) ? ['image' => $this->picture($x[1])] : []))->id, $rows);
    }

    private function picture(string $art): string
    {
        Storage::disk('public')->put($path = 'carrental/demo/'.Art::name($art), Art::read($art));

        return $path;
    }
}
