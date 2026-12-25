<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('doc_specialities', function (Blueprint $t) {
            $t->id();
            $t->string('name')->unique();
            $t->string('icon')->nullable();
            $t->timestamps();
        });
        Schema::create('doc_doctors', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $t->foreignId('doc_speciality_id')->constrained()->restrictOnDelete();
            $t->string('image')->nullable();
            $t->text('about')->nullable();
            $t->text('services')->nullable();
            $t->text('healthcare')->nullable();
            $t->string('working_time')->default('');
            $t->string('address')->default('');
            $t->decimal('lat', 10, 7)->default(0);
            $t->decimal('lon', 10, 7)->default(0);
            $t->decimal('fee', 10, 2)->default(0);
            $t->string('facebook_url')->nullable();
            $t->string('twitter_url')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('doc_schedules', function (Blueprint $t) {
            $t->id();
            $t->foreignId('doc_doctor_id')->constrained()->cascadeOnDelete();
            $t->unsignedTinyInteger('day'); // 0 = Monday
            $t->char('start_time', 5);
            $t->char('end_time', 5);
            $t->unsignedSmallInteger('duration')->default(30);
            $t->timestamps();
        });
        Schema::create('doc_holidays', function (Blueprint $t) {
            $t->id();
            $t->foreignId('doc_doctor_id')->constrained()->cascadeOnDelete();
            $t->date('start_date');
            $t->date('end_date');
            $t->string('description')->default('');
            $t->timestamps();
        });
        Schema::create('doc_appointments', function (Blueprint $t) {
            $t->id();
            $t->foreignId('customer_id')->constrained('users')->cascadeOnDelete();
            $t->foreignId('doc_doctor_id')->constrained()->cascadeOnDelete();
            $t->date('date');
            $t->unsignedSmallInteger('start_min'); // minutes after midnight
            $t->unsignedSmallInteger('end_min');
            $t->unsignedTinyInteger('status')->default(1); // 0 absent, 1 new, 3 accepted, 4 completed, 5 cancelled
            $t->string('phone')->default('');
            $t->text('description')->nullable(); // encrypted
            $t->string('prescription')->nullable(); // private disk
            $t->decimal('fee', 10, 2);
            $t->string('payment_type', 10)->default('COD');
            $t->boolean('is_paid')->default(false);
            $t->string('settled', 10)->nullable(); // paid_out or refunded
            $t->string('slot_key', 60)->nullable()->unique(); // set while the time is taken
            $t->timestamps();
            $t->index(['doc_doctor_id', 'date']);
        });
        Schema::create('doc_reviews', function (Blueprint $t) {
            $t->id();
            $t->foreignId('doc_doctor_id')->constrained()->cascadeOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->unsignedTinyInteger('rating');
            $t->text('description')->nullable();
            $t->timestamps();
            $t->unique(['doc_doctor_id', 'user_id']);
        });
    }

    public function down(): void
    {
        foreach (['doc_reviews', 'doc_appointments', 'doc_holidays', 'doc_schedules', 'doc_doctors', 'doc_specialities'] as $table) {
            Schema::dropIfExists($table);
        }
    }
};
