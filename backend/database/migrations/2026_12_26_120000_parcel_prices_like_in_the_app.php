<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * The store app has a base price, a size price and a distance price, and two ticks: "Charge per KG" and
 * "Charge per KM". The table had amounts in place of the ticks. Old rows are rewritten so that they cost the same.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('package_type_pricings', function (Blueprint $t) {
            $t->decimal('base_price', 12, 2)->default(0)->after('max_booking_days');
            $t->boolean('is_active')->default(true);
            $t->boolean('auto_assignment')->default(false);
        });
        // One column after the other: MySQL already sees the new values of the columns to the left.
        DB::table('package_type_pricings')->update(['base_price' => DB::raw('size_price + distance_price')]);
        DB::table('package_type_pricings')->update(['size_price' => DB::raw('price_per_kg')]);
        DB::table('package_type_pricings')->update(['distance_price' => DB::raw('price_per_km')]);
        DB::table('package_type_pricings')->update(['price_per_kg' => 1, 'price_per_km' => 1]);
        Schema::table('package_type_pricings', function (Blueprint $t) {
            $t->boolean('price_per_kg')->default(true)->change();
            $t->boolean('price_per_km')->default(true)->change();
        });
    }

    public function down(): void
    {
        Schema::table('package_type_pricings', function (Blueprint $t) {
            $t->decimal('price_per_kg', 12, 2)->default(0)->change();
            $t->decimal('price_per_km', 12, 2)->default(0)->change();
        });
        DB::table('package_type_pricings')->update(['price_per_kg' => DB::raw('size_price * price_per_kg'), 'price_per_km' => DB::raw('distance_price * price_per_km')]);
        DB::table('package_type_pricings')->update(['size_price' => DB::raw('base_price'), 'distance_price' => 0]);
        Schema::table('package_type_pricings', fn (Blueprint $t) => $t->dropColumn(['base_price', 'is_active', 'auto_assignment']));
    }
};
