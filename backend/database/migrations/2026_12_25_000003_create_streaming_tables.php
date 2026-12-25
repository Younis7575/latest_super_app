<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $video = function (Blueprint $t) {
            // 1 = YouTube video id, 2 = direct video link. The app picks the player from this.
            $t->unsignedTinyInteger('source_type')->default(2);
            $t->string('source_url', 1000)->nullable();
            $t->unsignedInteger('views_count')->default(0);
        };
        Schema::create('stream_titles', function (Blueprint $t) use ($video) {
            $t->id();
            $t->unsignedTinyInteger('content_type')->default(1); // 1 = movie, 2 = series
            $t->string('title');
            $t->text('description')->nullable();
            $t->string('duration')->default('');
            $t->string('poster')->nullable();
            $video($t);
            $t->boolean('is_featured')->default(false);
            $t->boolean('top_pickup')->default(false);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('category_stream_title', function (Blueprint $t) {
            $t->foreignId('category_id')->constrained()->cascadeOnDelete();
            $t->foreignId('stream_title_id')->constrained()->cascadeOnDelete();
            $t->primary(['category_id', 'stream_title_id']);
        });
        Schema::create('stream_seasons', function (Blueprint $t) {
            $t->id();
            $t->foreignId('stream_title_id')->constrained()->cascadeOnDelete();
            $t->string('title');
            $t->timestamps();
        });
        Schema::create('stream_episodes', function (Blueprint $t) use ($video) {
            $t->id();
            $t->foreignId('stream_season_id')->constrained()->cascadeOnDelete();
            $t->unsignedInteger('episode_number');
            $t->string('title');
            $t->text('description')->nullable();
            $t->string('duration')->default('');
            $t->string('episode_thumbnail')->nullable();
            $video($t);
            $t->timestamps();
        });
        Schema::create('stream_saves', function (Blueprint $t) {
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('stream_title_id')->constrained()->cascadeOnDelete();
            $t->primary(['user_id', 'stream_title_id']);
        });
    }

    public function down(): void
    {
        foreach (['stream_saves', 'stream_episodes', 'stream_seasons', 'category_stream_title', 'stream_titles'] as $t) {
            Schema::dropIfExists($t);
        }
    }
};
