<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('fundraising_campaigns', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->string('slug')->unique();
            $t->text('description');
            $t->decimal('goal', 12, 2);
            $t->string('image')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        // What was raised is always the sum of these rows.
        Schema::create('fundraising_donations', function (Blueprint $t) {
            $t->id();
            $t->foreignId('fundraising_campaign_id')->constrained();
            $t->foreignId('user_id')->constrained();
            $t->foreignId('wallet_transaction_id')->nullable()->constrained()->nullOnDelete();
            $t->decimal('amount', 12, 2);
            $t->timestamps();
        });
        Schema::create('fundraising_event_categories', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('slug')->unique();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('fundraising_events', function (Blueprint $t) {
            $t->id();
            $t->foreignId('fundraising_event_category_id')->constrained();
            $t->string('title');
            $t->string('slug')->unique();
            $t->text('details');
            $t->string('image')->nullable();
            $t->dateTime('starts_at');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
    }

    public function down(): void
    {
        foreach (['fundraising_events', 'fundraising_event_categories', 'fundraising_donations', 'fundraising_campaigns'] as $table) {
            Schema::dropIfExists($table);
        }
    }
};
