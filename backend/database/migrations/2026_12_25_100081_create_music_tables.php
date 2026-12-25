<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('music_songs', function (Blueprint $t) {
            $t->id();
            $t->string('title', 200);
            $t->string('artist', 200)->default('');
            $t->string('description', 1000)->nullable();
            $t->string('image')->nullable();
            $t->string('audio');
            $t->unsignedInteger('plays')->default(0);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('music_sections', function (Blueprint $t) {
            $t->id();
            $t->string('title', 200);
            $t->string('short_title', 200)->nullable();
            $t->string('layout', 20)->default('list_view');
            $t->unsignedInteger('sort')->default(0);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('music_section_song', function (Blueprint $t) {
            $t->foreignId('music_section_id')->constrained()->cascadeOnDelete();
            $t->foreignId('music_song_id')->constrained()->cascadeOnDelete();
            $t->primary(['music_section_id', 'music_song_id']);
        });
    }

    public function down(): void
    {
        foreach (['music_section_song', 'music_sections', 'music_songs'] as $t) {
            Schema::dropIfExists($t);
        }
    }
};
