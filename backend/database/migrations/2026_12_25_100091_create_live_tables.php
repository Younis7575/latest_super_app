<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('driver_locations', function (Blueprint $t) {
            $t->foreignId('user_id')->primary()->constrained()->cascadeOnDelete();
            $t->decimal('lat', 10, 7);
            $t->decimal('long', 10, 7);
            $t->float('rotation')->default(0);
            $t->timestamps();
        });
        // One order is offered to one driver at a time, and a driver sees one offer at a time.
        Schema::create('order_offers', function (Blueprint $t) {
            $t->id();
            $t->foreignId('order_id')->unique()->constrained()->cascadeOnDelete();
            $t->foreignId('driver_id')->unique()->constrained('users')->cascadeOnDelete();
            $t->json('alert');
            $t->timestamp('expires_at');
            $t->timestamps();
        });
        Schema::create('chat_messages', function (Blueprint $t) {
            $t->id();
            $t->foreignId('order_id')->constrained()->cascadeOnDelete();
            $t->string('channel', 20);
            $t->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $t->string('sender', 40);
            $t->text('text')->nullable();
            $t->string('photo')->nullable();
            $t->timestamps();
            $t->index(['order_id', 'channel', 'id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('chat_messages');
        Schema::dropIfExists('order_offers');
        Schema::dropIfExists('driver_locations');
    }
};
