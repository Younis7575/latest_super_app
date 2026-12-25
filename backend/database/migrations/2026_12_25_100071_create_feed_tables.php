<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('feed_posts', function (Blueprint $t) {
            $t->id();
            $t->string('app', 20); // twitter or instagram
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('parent_id')->nullable()->constrained('feed_posts')->cascadeOnDelete();
            $t->foreignId('root_id')->nullable()->constrained('feed_posts')->cascadeOnDelete();
            $t->string('short_name', 60);
            $t->string('long_name', 200)->default('');
            $t->text('body');
            $t->string('image_url', 1000)->default('');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
            $t->index(['app', 'parent_id', 'is_active', 'id']);
        });
        Schema::create('feed_marks', function (Blueprint $t) {
            $t->id();
            $t->foreignId('feed_post_id')->constrained()->cascadeOnDelete();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->string('kind', 10); // like, repost, save, hide
            $t->unique(['feed_post_id', 'user_id', 'kind']);
            $t->index(['user_id', 'kind']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('feed_marks');
        Schema::dropIfExists('feed_posts');
    }
};
