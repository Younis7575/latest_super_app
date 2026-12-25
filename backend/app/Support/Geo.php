<?php

namespace App\Support;

class Geo
{
    /** Straight-line distance in km. */
    public static function km(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        $a = sin(deg2rad($lat2 - $lat1) / 2) ** 2
            + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin(deg2rad($lng2 - $lng1) / 2) ** 2;

        return 6371 * 2 * asin(min(1, sqrt($a)));
    }

    /** Roads are longer than a straight line. */
    public static function roadKm(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        return round(self::km($lat1, $lng1, $lat2, $lng2) * 1.3, 2);
    }
}
