<?php

namespace Database\Seeders\Apps;

use App\Models;
use Database\Seeders\Art;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;

/** Made-up teams, matches and odds for local testing. */
class BettingSeeder extends Seeder
{
    public function run(): void
    {
        if (Models\BettingCategory::exists()) {
            return;
        }
        $football = Models\BettingCategory::create(['name' => 'Football']);
        $cricket = Models\BettingCategory::create(['name' => 'Cricket']);
        $city = $football->leagues()->create(['name' => 'City League'])->id;
        $cup = $cricket->leagues()->create(['name' => 'Demo Cup'])->id;

        // Long running, so the demo still has something to show weeks from now.
        foreach ([
            [$city, 'Red Lions', 'bt-red', 'Blue Sharks', 'bt-blue', -1, 60, [['Who will win?', ['Red Lions' => 1.8, 'Draw' => 3.2, 'Blue Sharks' => 2.4]], ['Both teams score', ['Yes' => 1.7, 'No' => 2.1]]]],
            [$cup, 'Green Hawks', 'bt-green', 'Gold Tigers', 'bt-gold', -1, 60, [['Who will win?', ['Green Hawks' => 1.9, 'Gold Tigers' => 1.95]]]],
            [$city, 'Purple Stars', 'bt-purple', 'Red Lions', 'bt-red', 30, 90, [['Who will win?', ['Purple Stars' => 2.2, 'Draw' => 3, 'Red Lions' => 2.05]]]],
            [$cup, 'Teal Waves', 'bt-teal', 'Green Hawks', 'bt-green', 45, 90, [['Who will win?', ['Teal Waves' => 2.5, 'Green Hawks' => 1.55]]]],
        ] as [$league, $one, $logo1, $two, $logo2, $from, $to, $questions]) {
            $m = Models\BettingMatch::create([
                'betting_league_id' => $league, 'team_1' => $one, 'team_2' => $two, 'team_1_image' => $this->picture($logo1), 'team_2_image' => $this->picture($logo2),
                'starts_at' => now()->addDays($from), 'ends_at' => now()->addDays($to),
            ]);
            foreach ($questions as [$text, $options]) {
                $q = $m->questions()->create(['question' => $text]);
                foreach ($options as $name => $ratio) {
                    $q->options()->create(['name' => $name, 'ratio' => $ratio]);
                }
            }
        }

        foreach (['Football weekend' => 'bt-ban-football', 'Cricket season' => 'bt-ban-cricket'] as $title => $art) {
            Models\BettingBanner::create(['title' => $title, 'image' => $this->picture($art)]);
        }
        foreach (['City League starts again' => 'bt-news-ball', 'Demo Cup teams are known' => 'bt-news-bat'] as $title => $art) {
            Models\BettingNews::create(['title' => $title, 'image' => $this->picture($art), 'description' => 'Demo news. Change it in the admin panel.']);
        }
    }

    private function picture(string $art): string
    {
        Storage::disk('public')->put($path = 'betting/'.Art::name($art), Art::read($art));

        return $path;
    }
}
