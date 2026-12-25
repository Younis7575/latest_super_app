<?php

namespace Database\Seeders;

use App\Models;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;

/** Made-up films, books and posts for local testing. On a live server only with SEED_DEMO=true. */
class MediaSeeder extends Seeder
{
    public function run(): void
    {
        $this->streaming();
        if (Models\Movie::exists() || Models\SocialPost::exists()) {
            return;
        }
        $cat = fn ($slug, $name, $photo) => Models\Category::create(['vendor_type_id' => Models\VendorType::where('slug', $slug)->value('id'), 'name' => $name, 'photo' => 'demo/'.Art::name($photo)])->id;

        $room = Models\CinemaRoom::create(['name' => 'Hall 1'])->id;
        $room2 = Models\CinemaRoom::create(['name' => 'Hall 2'])->id;
        $action = $cat('ticket', 'Action', 'cat-movies');
        $family = $cat('ticket', 'Family', 'cat-kids');
        foreach ([['Journey to the Moon', $action, $room, '2h 05m', 'mv-space'], ['City at Night', $action, $room2, '1h 48m', 'mv-city'], ['The Big Picnic', $family, $room2, '1h 30m', 'mv-family']] as [$name, $c, $r, $time, $art]) {
            Models\Movie::create(['name' => $name, 'category_id' => $c, 'cinema_room_id' => $r, 'duration' => $time, 'details' => 'Demo film. Change it in the admin panel.', 'image' => $this->picture($art, 'movies')]);
        }

        $novels = $cat('ebook', 'Stories', 'cat-novels');
        $learn = $cat('ebook', 'Learning', 'cat-learn');
        foreach ([['Short Stories', $novels, 'bk-story', 'book-stories'], ['Home Cooking', $learn, 'bk-cook', 'book-cooking'], ['First Steps in Code', $learn, 'bk-code', 'book-code']] as [$name, $c, $art, $file]) {
            Storage::disk('public')->put($pdf = "ebook-files/{$file}.pdf", file_get_contents(database_path("seeders/art/{$file}.pdf")));
            Models\Ebook::create(['name' => $name, 'category_id' => $c, 'author_name' => 'Demo Author', 'description' => 'Demo book. Change it in the admin panel.', 'pdf' => $pdf, 'poster' => $this->picture($art, 'ebooks'), 'publish_date' => '2026-01-01']);
        }

        $users = Models\User::whereIn('email', ['customer@superapp.test', 'driver@gmail.com'])->pluck('id');
        foreach ([['Morning in the hills', 1, 'so-hills'], ['Tea break', 1, 'so-tea'], ['Weekend ride', 2, 'so-bike'], ['Today', 3, 'so-tea']] as $i => [$title, $type, $art]) {
            Models\SocialPost::create(['user_id' => $users[$i % $users->count()], 'title' => $title, 'type' => $type, 'image' => $this->picture($art, 'social')]);
        }
    }

    private function streaming(): void
    {
        if (Models\StreamTitle::exists()) {
            return;
        }
        $type = Models\VendorType::where('slug', 'streaming')->value('id');
        $cat = fn ($name, $art) => Models\Category::create(['vendor_type_id' => $type, 'name' => $name, 'photo' => 'demo/'.Art::name($art)])->id;
        $films = $cat('Adventure', 'mv-space');
        $family = $cat('Family', 'mv-family');
        // A short sample clip from the Flutter documentation.
        $clip = ['source_type' => 2, 'source_url' => 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'];
        foreach ([['Space Trip', $films, 'mv-space'], ['Night City', $films, 'mv-city'], ['Picnic Day', $family, 'mv-family']] as [$title, $c, $art]) {
            Models\StreamTitle::create($clip + ['title' => $title, 'duration' => '4s', 'description' => 'Demo film. Change it in the admin panel.', 'poster' => $this->picture($art, 'streaming'), 'is_featured' => true, 'top_pickup' => true])->categories()->attach($c);
        }
        $series = Models\StreamTitle::create($clip + ['content_type' => 2, 'title' => 'City Stories', 'description' => 'Demo series.', 'poster' => $this->picture('mv-city', 'streaming'), 'is_featured' => true, 'top_pickup' => true]);
        $series->categories()->attach($family);
        $season = $series->seasons()->create(['title' => 'Season 1']);
        foreach ([1 => 'The start', 2 => 'The bridge'] as $n => $title) {
            $season->episodes()->create($clip + ['episode_number' => $n, 'title' => $title, 'duration' => '4s']);
        }
    }

    private function picture(string $art, string $folder): string
    {
        Storage::disk('public')->put($path = "{$folder}/".Art::name($art), Art::read($art));

        return $path;
    }
}
