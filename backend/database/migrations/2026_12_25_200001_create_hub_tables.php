<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** Apps 40 and up. They share these tables; `kind` decides the rules, `style` and the colours the look. */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('hub_apps', function (Blueprint $t) {
            $t->id();
            $t->foreignId('vendor_type_id')->unique()->constrained()->cascadeOnDelete();
            $t->string('kind', 20);
            $t->string('style', 20)->default('grid');
            $t->string('accent', 7)->default('#FFB300');
            $t->boolean('dark')->default(false);
            $t->string('tagline')->nullable();
            // text, because MySQL's json sorts the keys and the order is the order on the screen
            $t->text('config')->nullable();
            $t->text('fields')->nullable();
            $t->timestamps();
        });
        Schema::create('hub_groups', function (Blueprint $t) {
            $t->id();
            $t->foreignId('hub_app_id')->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->unsignedInteger('sort')->default(0);
            $t->timestamps();
        });
        Schema::create('hub_items', function (Blueprint $t) {
            $t->id();
            $t->foreignId('hub_app_id')->constrained()->cascadeOnDelete();
            $t->foreignId('hub_group_id')->nullable()->constrained()->nullOnDelete();
            $t->foreignId('user_id')->nullable()->constrained()->cascadeOnDelete();
            $t->string('title');
            $t->string('subtitle')->nullable();
            $t->text('description')->nullable();
            $t->string('photo')->nullable();
            $t->decimal('price', 14, 2)->default(0);
            $t->decimal('old_price', 14, 2)->nullable();
            $t->string('unit', 30)->nullable();
            // Pieces, rooms, spaces, seats or vouchers. Empty = no limit.
            $t->unsignedInteger('stock')->nullable();
            $t->string('address')->nullable();
            $t->decimal('lat', 10, 7)->nullable();
            $t->decimal('lng', 10, 7)->nullable();
            $t->dateTime('starts_at')->nullable();
            $t->dateTime('ends_at')->nullable();
            $t->json('meta')->nullable();
            $t->string('status', 12)->default('open');
            $t->boolean('featured')->default(false);
            $t->boolean('is_active')->default(true);
            $t->unsignedInteger('sort')->default(0);
            $t->timestamps();
            $t->index(['hub_app_id', 'is_active', 'status']);
        });
        Schema::create('hub_members', function (Blueprint $t) {
            $t->id();
            $t->foreignId('hub_app_id')->constrained()->cascadeOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->string('phone')->nullable();
            $t->string('city')->nullable();
            $t->string('business')->nullable();
            $t->text('about')->nullable();
            // null, pending, approved or rejected
            $t->string('partner', 12)->nullable();
            $t->timestamps();
            $t->unique(['hub_app_id', 'user_id']);
        });
        Schema::create('hub_entries', function (Blueprint $t) {
            $t->id();
            $t->string('code', 14)->unique();
            $t->foreignId('hub_app_id')->constrained()->cascadeOnDelete();
            $t->foreignId('hub_item_id')->nullable()->constrained()->nullOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            // The seller; empty = the company itself.
            $t->foreignId('owner_id')->nullable()->constrained('users')->nullOnDelete();
            $t->string('type', 20);
            $t->string('title');
            $t->unsignedInteger('qty')->default(1);
            $t->decimal('amount', 14, 2)->default(0);
            $t->dateTime('starts_at')->nullable();
            $t->dateTime('ends_at')->nullable();
            $t->string('status', 12)->default('pending');
            $t->json('data')->nullable();
            $t->string('file')->nullable();
            $t->unsignedBigInteger('file_size')->default(0);
            $t->boolean('paid')->default(false);
            // refunded or paid_out
            $t->string('settled', 12)->nullable();
            $t->timestamps();
            $t->index(['hub_app_id', 'user_id', 'type']);
            $t->index(['hub_item_id', 'status', 'starts_at']);
            $t->index('owner_id');
        });
        Schema::create('hub_saved', function (Blueprint $t) {
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('hub_item_id')->constrained()->cascadeOnDelete();
            $t->primary(['user_id', 'hub_item_id']);
        });
        Schema::create('hub_reviews', function (Blueprint $t) {
            $t->id();
            $t->foreignId('hub_item_id')->constrained()->cascadeOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->unsignedTinyInteger('stars');
            $t->string('text', 1000)->nullable();
            $t->timestamps();
            $t->unique(['hub_item_id', 'user_id']);
        });
        Schema::create('hub_messages', function (Blueprint $t) {
            $t->id();
            $t->foreignId('hub_app_id')->constrained()->cascadeOnDelete();
            $t->foreignId('from_id')->constrained('users')->cascadeOnDelete();
            $t->foreignId('to_id')->constrained('users')->cascadeOnDelete();
            $t->text('body');
            $t->timestamp('read_at')->nullable();
            $t->timestamps();
            $t->index(['hub_app_id', 'from_id', 'to_id']);
            $t->index(['hub_app_id', 'to_id', 'read_at']);
        });
        // Only what two phones need to find each other; picture and sound go straight between them.
        Schema::create('hub_calls', function (Blueprint $t) {
            $t->id();
            $t->foreignId('caller_id')->constrained('users')->cascadeOnDelete();
            $t->foreignId('callee_id')->constrained('users')->cascadeOnDelete();
            $t->boolean('video')->default(true);
            $t->mediumText('offer');
            $t->mediumText('answer')->nullable();
            // ringing, active, ended, declined or missed
            $t->string('status', 10)->default('ringing');
            $t->timestamp('answered_at')->nullable();
            $t->timestamp('ended_at')->nullable();
            $t->timestamps();
            $t->index(['callee_id', 'status']);
        });
    }

    public function down(): void
    {
        foreach (['hub_calls', 'hub_messages', 'hub_reviews', 'hub_saved', 'hub_entries', 'hub_members', 'hub_items', 'hub_groups', 'hub_apps'] as $t) {
            Schema::dropIfExists($t);
        }
    }
};
