<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('con_main_categories', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('icon')->nullable();
            $t->timestamps();
        });
        Schema::create('con_categories', function (Blueprint $t) {
            $t->id();
            $t->foreignId('con_main_category_id')->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->string('slug')->unique();
            $t->timestamps();
        });
        Schema::create('con_firms', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('slug')->unique();
            $t->string('website')->nullable();
            $t->text('description')->nullable();
            $t->string('address')->default('');
            $t->string('image')->nullable();
            $t->boolean('is_featured')->default(false);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('con_lawyers', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $t->foreignId('con_firm_id')->nullable()->constrained()->nullOnDelete();
            $t->string('user_name', 80)->unique();
            $t->string('first_name', 120);
            $t->string('last_name', 120)->default('');
            $t->text('description')->nullable();
            $t->string('address_line_1')->default('');
            $t->string('address_line_2')->default('');
            $t->string('zip_code', 20)->default('');
            $t->string('image')->nullable();
            $t->boolean('is_featured')->default(false);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('con_category_lawyer', function (Blueprint $t) {
            $t->foreignId('con_category_id')->constrained()->cascadeOnDelete();
            $t->foreignId('con_lawyer_id')->constrained()->cascadeOnDelete();
            $t->primary(['con_category_id', 'con_lawyer_id']);
        });
        // Chat needs no time: one row without a day, only for its fee.
        Schema::create('con_schedules', function (Blueprint $t) {
            $t->id();
            $t->foreignId('con_lawyer_id')->constrained()->cascadeOnDelete();
            $t->unsignedTinyInteger('type'); // 1 video, 2 audio, 3 chat
            $t->unsignedTinyInteger('day')->nullable(); // 0 = Monday
            $t->char('start_time', 5)->nullable();
            $t->char('end_time', 5)->nullable();
            $t->unsignedSmallInteger('duration')->nullable();
            $t->decimal('fee', 10, 2)->default(0);
            $t->timestamps();
            $t->index(['con_lawyer_id', 'type', 'day']);
        });
        Schema::create('con_appointments', function (Blueprint $t) {
            $t->id();
            $t->foreignId('customer_id')->constrained('users')->cascadeOnDelete();
            $t->foreignId('con_lawyer_id')->constrained()->cascadeOnDelete();
            $t->unsignedTinyInteger('type');
            $t->date('date');
            $t->unsignedSmallInteger('start_min')->nullable();
            $t->unsignedSmallInteger('end_min')->nullable();
            $t->unsignedTinyInteger('status')->default(1); // 1 new, 2 accepted, 3 rejected, 5 completed
            $t->text('question')->nullable(); // encrypted
            $t->decimal('fee', 10, 2);
            $t->boolean('is_paid')->default(false);
            $t->string('settled', 10)->nullable();
            $t->string('slot_key', 60)->nullable()->unique();
            $t->timestamps();
            $t->index(['con_lawyer_id', 'date']);
        });
        Schema::create('con_reviews', function (Blueprint $t) {
            $t->id();
            $t->foreignId('con_lawyer_id')->constrained()->cascadeOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->unsignedTinyInteger('rating');
            $t->text('comment')->nullable();
            $t->timestamps();
            $t->unique(['con_lawyer_id', 'user_id']);
        });
        Schema::create('con_posts', function (Blueprint $t) {
            $t->id();
            $t->foreignId('con_lawyer_id')->nullable()->constrained()->nullOnDelete();
            $t->string('name');
            $t->text('description');
            $t->string('image')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
    }

    public function down(): void
    {
        foreach (['con_posts', 'con_reviews', 'con_appointments', 'con_schedules', 'con_category_lawyer', 'con_lawyers', 'con_firms', 'con_categories', 'con_main_categories'] as $table) {
            Schema::dropIfExists($table);
        }
    }
};
