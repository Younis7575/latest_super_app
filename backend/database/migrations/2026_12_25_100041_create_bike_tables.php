<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('bike_bikes', function (Blueprint $t) {
            $t->id();
            $t->foreignId('owner_id')->constrained('users')->cascadeOnDelete();
            $t->string('name');
            $t->string('model')->nullable();
            $t->string('type')->nullable();
            $t->unsignedTinyInteger('seats')->default(1);
            $t->string('color')->nullable();
            $t->string('buy_date')->nullable();
            $t->text('details')->nullable();
            $t->string('number')->nullable();
            // The app reads whole numbers here.
            $t->unsignedInteger('rent_price');
            $t->string('owner_name')->nullable();
            $t->string('photo')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('bike_rentals', function (Blueprint $t) {
            $t->id();
            $t->foreignId('bike_id')->constrained('bike_bikes')->cascadeOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->date('starts_on');
            $t->date('ends_on'); // Last day of the rental, included.
            $t->unsignedInteger('daily_price');
            $t->unsignedInteger('total');
            $t->string('status')->default('booked'); // booked, completed, cancelled
            $t->timestamps();
            $t->index(['bike_id', 'starts_on', 'ends_on']);
        });
        Schema::create('bike_favourites', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('bike_id')->constrained('bike_bikes')->cascadeOnDelete();
            $t->timestamps();
            $t->unique(['user_id', 'bike_id']);
        });
    }

    public function down(): void
    {
        foreach (['bike_favourites', 'bike_rentals', 'bike_bikes'] as $table) {
            Schema::dropIfExists($table);
        }
    }
};
