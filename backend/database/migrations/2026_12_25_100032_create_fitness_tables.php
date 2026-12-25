<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Body parts, equipment, levels, workout types, diet and product categories: all a name with a picture.
        Schema::create('fitness_terms', function (Blueprint $t) {
            $t->id();
            $t->string('kind', 30)->index();
            $t->string('title');
            $t->string('image')->nullable();
            $t->unsignedInteger('sort')->default(0);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('fitness_exercises', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->string('image')->nullable();
            $t->string('video_url', 1000)->nullable();
            $t->string('type', 20)->default('sets'); // sets, duration
            $t->string('based', 20)->default('reps'); // reps, time
            $t->string('duration', 8)->nullable(); // HH:MM:SS
            $t->json('sets')->nullable();
            $t->foreignId('equipment_id')->nullable()->constrained('fitness_terms')->nullOnDelete();
            $t->foreignId('level_id')->nullable()->constrained('fitness_terms')->nullOnDelete();
            $t->text('instruction')->nullable();
            $t->text('tips')->nullable();
            $t->boolean('is_premium')->default(false);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('fitness_exercise_body_part', function (Blueprint $t) {
            $t->foreignId('fitness_exercise_id')->constrained()->cascadeOnDelete();
            $t->foreignId('fitness_term_id')->constrained()->cascadeOnDelete();
            $t->primary(['fitness_exercise_id', 'fitness_term_id'], 'fitness_exercise_body_part_pk');
        });
        Schema::create('fitness_workouts', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->string('image')->nullable();
            $t->text('description')->nullable();
            $t->foreignId('level_id')->nullable()->constrained('fitness_terms')->nullOnDelete();
            $t->foreignId('workout_type_id')->nullable()->constrained('fitness_terms')->nullOnDelete();
            $t->boolean('is_premium')->default(false);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('fitness_workout_days', function (Blueprint $t) {
            $t->id();
            $t->foreignId('fitness_workout_id')->constrained()->cascadeOnDelete();
            $t->unsignedInteger('sequence')->default(1);
            $t->boolean('is_rest')->default(false);
            $t->timestamps();
        });
        Schema::create('fitness_day_exercises', function (Blueprint $t) {
            $t->id();
            $t->foreignId('fitness_workout_day_id')->constrained()->cascadeOnDelete();
            $t->foreignId('fitness_exercise_id')->constrained()->cascadeOnDelete();
            $t->unsignedInteger('sequence')->default(1);
            $t->timestamps();
        });
        Schema::create('fitness_diets', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->string('image')->nullable();
            $t->foreignId('category_id')->nullable()->constrained('fitness_terms')->nullOnDelete();
            foreach (['calories', 'carbs', 'protein', 'fat', 'servings', 'total_time'] as $c) {
                $t->string($c, 30)->default('');
            }
            $t->text('ingredients')->nullable();
            $t->text('description')->nullable();
            $t->boolean('is_featured')->default(false);
            $t->boolean('is_premium')->default(false);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('fitness_products', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->string('image')->nullable();
            $t->foreignId('category_id')->nullable()->constrained('fitness_terms')->nullOnDelete();
            $t->unsignedInteger('price')->default(0); // whole number: the app has an int here
            $t->string('affiliate_link', 1000);
            $t->text('description')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        foreach (['fitness_workout', 'fitness_diet'] as $item) {
            Schema::create("{$item}_favourites", function (Blueprint $t) use ($item) {
                $t->foreignId('user_id')->constrained()->cascadeOnDelete();
                $t->foreignId("{$item}_id")->constrained()->cascadeOnDelete();
                $t->primary(['user_id', "{$item}_id"]);
            });
        }
        Schema::create('fitness_notices', function (Blueprint $t) {
            $t->id();
            $t->string('subject');
            $t->text('message');
            $t->string('image')->nullable();
            $t->timestamps();
        });
        Schema::create('fitness_notice_reads', function (Blueprint $t) {
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('fitness_notice_id')->constrained()->cascadeOnDelete();
            $t->timestamp('read_at');
            $t->primary(['user_id', 'fitness_notice_id']);
        });
    }

    public function down(): void
    {
        foreach (['notice_reads', 'notices', 'diet_favourites', 'workout_favourites', 'products', 'diets', 'day_exercises', 'workout_days', 'workouts', 'exercise_body_part', 'exercises', 'terms'] as $table) {
            Schema::dropIfExists("fitness_{$table}");
        }
    }
};
