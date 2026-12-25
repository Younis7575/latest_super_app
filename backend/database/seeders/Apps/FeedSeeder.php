<?php

namespace Database\Seeders\Apps;

use App\Models\FeedPost;
use App\Models\User;
use Database\Seeders\Art;
use Illuminate\Database\Seeder;

class FeedSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::where('email', 'customer@superapp.test')->first();
        if (! $user || FeedPost::exists()) {
            return;
        }
        $picture = fn (string $name) => 'storage/demo/'.Art::name($name);
        $add = fn (string $app, string $title, string $text, string $image = '', ?FeedPost $to = null) => FeedPost::create([
            'app' => $app, 'user_id' => $user->id, 'short_name' => 'demo', 'long_name' => $title, 'body' => $text, 'image_url' => $image, 'parent_id' => $to?->id, 'root_id' => $to?->id,
        ]);
        $first = $add('twitter', 'Welcome', 'This is a demo post. Tap + to write your own.');
        $add('twitter', '', 'And this is a demo answer.', '', $first);
        $add('twitter', 'Morning ride', 'Ten kilometres before breakfast.', $picture('so-bike'));
        $talk = $add('reddit', 'What should we build next?', 'A demo topic. Vote with the thumbs and answer in the comments.');
        $add('reddit', '', 'A demo comment.', '', $talk);
        $add('reddit', 'Best tea in town', 'Another demo topic with a picture.', $picture('so-tea'));
        $add('instagram', 'Tea time', 'A demo picture post.', $picture('so-tea'));
        $add('instagram', 'Into the hills', 'Weekend plans.', $picture('so-hills'));
    }
}
