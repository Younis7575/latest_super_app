<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    private const SETTINGS = [
        'car_rental_tax' => ['Tax on a booking', '0', 'Whole number, percent'],
        'car_rental_min_payout' => ['Smallest payout an owner can ask for', '10', 'The app itself refuses less than 10'],
    ];

    public function up(): void
    {
        Schema::create('carrental_cities', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        foreach (['carrental_types', 'carrental_brands', 'carrental_facilities'] as $table) {
            Schema::create($table, function (Blueprint $t) {
                $t->id();
                $t->string('title');
                $t->string('image')->nullable();
                $t->boolean('is_active')->default(true);
                $t->timestamps();
            });
        }
        Schema::create('carrental_banners', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->string('image');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('carrental_cars', function (Blueprint $t) {
            $t->id();
            $t->foreignId('owner_id')->constrained('users')->cascadeOnDelete();
            $t->foreignId('type_id')->constrained('carrental_types')->restrictOnDelete();
            $t->foreignId('brand_id')->constrained('carrental_brands')->restrictOnDelete();
            $t->foreignId('city_id')->constrained('carrental_cities')->restrictOnDelete();
            $t->string('title');
            $t->string('number');
            $t->json('images');
            $t->json('gallery')->nullable();
            $t->json('facility_ids')->nullable();
            $t->unsignedSmallInteger('seats')->default(4);
            $t->boolean('has_ac')->default(true);
            $t->boolean('is_automatic')->default(false);
            $t->string('driver_name')->nullable();
            $t->string('driver_mobile')->nullable();
            $t->decimal('price', 10, 2);
            $t->decimal('price_with_driver', 10, 2)->default(0);
            $t->boolean('per_hour')->default(false);
            $t->unsignedInteger('min_hours')->default(1);
            $t->string('engine_hp')->nullable();
            $t->unsignedTinyInteger('fuel')->default(0); // Position in the app's list: petrol, diesel, electric, CNG, petrol and CNG
            $t->string('total_km')->nullable();
            $t->text('description')->nullable();
            $t->string('address');
            $t->decimal('lat', 10, 7);
            $t->decimal('lng', 10, 7);
            $t->boolean('is_published')->default(true);
            $t->boolean('is_featured')->default(false);
            $t->timestamps();
        });
        Schema::create('carrental_favourites', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('car_id')->constrained('carrental_cars')->cascadeOnDelete();
            $t->timestamps();
            $t->unique(['user_id', 'car_id']);
        });
        Schema::create('carrental_coupons', function (Blueprint $t) {
            $t->id();
            $t->string('code')->unique();
            $t->string('title');
            $t->string('subtitle')->nullable();
            $t->text('description')->nullable();
            $t->string('image')->nullable();
            // The app parses the smallest amount as a whole number.
            $t->unsignedInteger('min_amount')->default(0);
            $t->decimal('amount', 10, 2);
            $t->date('expires_on');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('carrental_bookings', function (Blueprint $t) {
            $t->id();
            $t->foreignId('car_id')->constrained('carrental_cars')->restrictOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('coupon_id')->nullable()->constrained('carrental_coupons')->nullOnDelete();
            $t->dateTime('pickup_at');
            $t->dateTime('return_at');
            $t->boolean('with_driver')->default(false);
            $t->boolean('per_hour');
            $t->unsignedInteger('units'); // Hours or days, see per_hour
            $t->decimal('price', 10, 2);
            $t->decimal('subtotal', 12, 2);
            $t->unsignedTinyInteger('tax_percent')->default(0);
            $t->decimal('tax', 12, 2)->default(0);
            $t->decimal('discount', 12, 2)->default(0);
            $t->decimal('wallet_amount', 12, 2)->default(0);
            $t->decimal('due_amount', 12, 2); // Paid to the owner at pick-up
            $t->string('status')->default('Pending'); // Pending, Pick_up, Drop, Completed, Cancelled: words the app compares
            $t->string('pickup_otp', 4);
            $t->string('drop_otp', 4);
            $t->timestamp('pickup_verified_at')->nullable();
            $t->timestamp('drop_verified_at')->nullable();
            $t->json('interior_photos')->nullable();
            $t->json('exterior_photos')->nullable();
            $t->string('cancel_reason')->nullable();
            $t->unsignedTinyInteger('rating')->nullable();
            $t->string('review', 1000)->nullable();
            $t->timestamp('reviewed_at')->nullable();
            $t->timestamps();
            $t->index(['car_id', 'pickup_at', 'return_at']);
        });
        Schema::create('carrental_notices', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->string('title');
            $t->string('description', 500);
            $t->timestamps();
        });
        Schema::create('carrental_payouts', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->decimal('amount', 12, 2);
            $t->string('method');
            $t->string('account_number')->nullable();
            $t->string('bank_name')->nullable();
            $t->string('account_name')->nullable();
            $t->string('ifsc_code')->nullable();
            $t->string('upi_id')->nullable();
            $t->string('paypal_id')->nullable();
            $t->string('status')->default('pending'); // pending, completed, rejected
            $t->string('proof')->nullable();
            $t->timestamps();
        });
        foreach (self::SETTINGS as $key => [$label, $value, $help]) {
            DB::table('settings')->insertOrIgnore(['group' => 'Car rental', 'key' => $key, 'label' => $label, 'value' => $value, 'help' => $help, 'created_at' => now(), 'updated_at' => now()]);
        }
        cache()->forget('settings');
    }

    public function down(): void
    {
        foreach (['payouts', 'notices', 'bookings', 'coupons', 'favourites', 'cars', 'banners', 'facilities', 'brands', 'types', 'cities'] as $table) {
            Schema::dropIfExists("carrental_{$table}");
        }
        DB::table('settings')->whereIn('key', array_keys(self::SETTINGS))->delete();
        cache()->forget('settings');
    }
};
