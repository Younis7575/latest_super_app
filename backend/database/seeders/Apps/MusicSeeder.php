<?php

namespace Database\Seeders\Apps;

use App\Models\MusicSection;
use App\Models\MusicSong;
use Database\Seeders\Art;
use Illuminate\Database\Seeder;

/** Three short tunes made for this project, so that the player has something to play. */
class MusicSeeder extends Seeder
{
    public function run(): void
    {
        if (MusicSong::exists()) {
            return;
        }
        // Everything in seeders/art is copied to demo/ by DatabaseSeeder.
        $ids = collect([['Morning Light', 'mu-morning', 'so-tea'], ['Quiet Night', 'mu-night', 'so-hills'], ['City Ride', 'mu-ride', 'so-bike']])
            ->map(fn ($s) => MusicSong::create(['title' => $s[0], 'artist' => 'Demo tunes', 'audio' => "demo/{$s[1]}.m4a", 'image' => 'demo/'.Art::name("{$s[2]}")])->id);
        MusicSection::create(['title' => 'New songs', 'short_title' => 'Just added', 'layout' => 'list_view', 'sort' => 1])->songs()->sync($ids);
        MusicSection::create(['title' => 'For you', 'short_title' => 'Pick a mood', 'layout' => 'square', 'sort' => 2])->songs()->sync($ids);
    }
}
