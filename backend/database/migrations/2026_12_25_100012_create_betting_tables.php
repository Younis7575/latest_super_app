<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('betting_categories', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('slug')->unique();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('betting_leagues', function (Blueprint $t) {
            $t->id();
            $t->foreignId('betting_category_id')->constrained();
            $t->string('name');
            $t->string('slug')->unique();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('betting_matches', function (Blueprint $t) {
            $t->id();
            $t->foreignId('betting_league_id')->constrained();
            $t->string('team_1');
            $t->string('team_2');
            $t->string('team_1_image')->nullable();
            $t->string('team_2_image')->nullable();
            $t->dateTime('starts_at');
            $t->dateTime('ends_at'); // Betting stops here.
            $t->boolean('is_active')->default(true);
            $t->timestamps();
            $t->index(['is_active', 'ends_at']);
        });
        Schema::create('betting_questions', function (Blueprint $t) {
            $t->id();
            $t->foreignId('betting_match_id')->constrained()->cascadeOnDelete();
            $t->string('question');
            $t->string('status', 20)->default('open'); // open, closed, settled, cancelled
            $t->unsignedBigInteger('winning_option_id')->nullable();
            $t->dateTime('settled_at')->nullable();
            $t->timestamps();
        });
        Schema::create('betting_options', function (Blueprint $t) {
            $t->id();
            $t->foreignId('betting_question_id')->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->decimal('ratio', 8, 2);
            $t->decimal('min_stake', 12, 2)->default(1);
            $t->decimal('max_stake', 12, 2)->default(500);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        // Ratio and payout are fixed when the bet is placed, so later changes to the odds do not touch it.
        Schema::create('betting_bets', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained();
            $t->foreignId('betting_match_id')->constrained();
            $t->foreignId('betting_question_id')->constrained();
            $t->foreignId('betting_option_id')->constrained();
            $t->decimal('stake', 12, 2);
            $t->decimal('ratio', 8, 2);
            $t->decimal('payout', 14, 2);
            $t->decimal('balance_after', 14, 2);
            $t->tinyInteger('status')->default(0); // The app's numbers: 0 pending, 1 won, 2 refunded, -1 lost
            $t->dateTime('settled_at')->nullable();
            $t->timestamps();
        });
        Schema::create('betting_banners', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->string('image');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('betting_news', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->string('slug')->unique();
            $t->text('description');
            $t->string('image')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
    }

    public function down(): void
    {
        foreach (['news', 'banners', 'bets', 'options', 'questions', 'matches', 'leagues', 'categories'] as $table) {
            Schema::dropIfExists("betting_{$table}");
        }
    }
};
