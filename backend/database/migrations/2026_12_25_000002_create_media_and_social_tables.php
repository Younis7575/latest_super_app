<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Posts, reels and stories share one table: the app reads comments of all three from comments/get/{id}.
        Schema::create('social_posts', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->unsignedTinyInteger('type')->default(1);
            $t->string('title')->default('');
            $t->string('image');
            $t->unsignedInteger('total_view')->default(0);
            $t->unsignedInteger('total_share')->default(0);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
            $t->index(['type', 'is_active']);
        });
        Schema::create('social_likes', function (Blueprint $t) {
            $t->id();
            $t->foreignId('social_post_id')->constrained()->cascadeOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->unique(['social_post_id', 'user_id']);
        });
        Schema::create('social_votes', function (Blueprint $t) {
            $t->id();
            $t->foreignId('social_post_id')->constrained()->cascadeOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->boolean('hot');
            $t->unique(['social_post_id', 'user_id']);
        });
        Schema::create('social_comments', function (Blueprint $t) {
            $t->id();
            $t->foreignId('social_post_id')->constrained()->cascadeOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->string('comment', 1000);
            $t->timestamps();
        });

        Schema::create('cinema_rooms', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->timestamps();
        });
        Schema::create('movies', function (Blueprint $t) {
            $t->id();
            $t->foreignId('category_id')->nullable()->constrained()->nullOnDelete();
            $t->foreignId('cinema_room_id')->constrained();
            $t->string('name');
            $t->text('details')->nullable();
            $t->string('duration')->default('');
            $t->string('image')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('movie_tickets', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('movie_id')->constrained();
            $t->foreignId('cinema_room_id')->constrained();
            $t->string('session', 20);
            $t->string('day', 60);
            $t->timestamps();
        });
        Schema::create('movie_ticket_seats', function (Blueprint $t) {
            $t->id();
            $t->foreignId('movie_ticket_id')->constrained()->cascadeOnDelete();
            $t->foreignId('cinema_room_id')->constrained();
            $t->string('session', 20);
            $t->string('day', 60);
            $t->string('seat', 10);
            $t->unique(['cinema_room_id', 'session', 'day', 'seat']);
        });

        Schema::create('ebooks', function (Blueprint $t) {
            $t->id();
            $t->foreignId('category_id')->nullable()->constrained()->nullOnDelete();
            $t->string('name');
            $t->string('author_name')->default('');
            $t->text('description')->nullable();
            $t->string('poster')->nullable();
            $t->string('pdf')->nullable();
            $t->string('url')->nullable();
            $t->date('publish_date')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
    }

    public function down(): void
    {
        foreach (['ebooks', 'movie_ticket_seats', 'movie_tickets', 'movies', 'cinema_rooms', 'social_comments', 'social_votes', 'social_likes', 'social_posts'] as $t) {
            Schema::dropIfExists($t);
        }
    }
};
