<?php

namespace Database\Seeders\Apps;

use App\Models;
use Database\Seeders\Art;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;

/** Made-up campaigns and events for local testing. */
class FundraisingSeeder extends Seeder
{
    public function run(): void
    {
        if (Models\FundraisingCampaign::exists() || Models\FundraisingEventCategory::exists()) {
            return;
        }
        foreach ([
            ['Clean water for villages', 5000, 'fr-water', 'Help us put hand pumps in villages where families walk far for water.'],
            ['Books for every child', 2500, 'fr-school', 'School bags, books and pens for children who have none.'],
            ['Free health camp', 8000, 'fr-health', 'A weekend camp with doctors, check-ups and medicine at no cost.'],
        ] as [$title, $goal, $art, $text]) {
            Models\FundraisingCampaign::create(['title' => $title, 'goal' => $goal, 'image' => $this->picture($art), 'description' => "<p>{$text}</p><p>Demo campaign. Change it in the admin panel.</p>"]);
        }

        $community = Models\FundraisingEventCategory::create(['name' => 'Community'])->id;
        $sport = Models\FundraisingEventCategory::create(['name' => 'Sport'])->id;
        foreach ([
            ['Tree planting day', $community, 10, 'fr-trees', 'Bring a friend and plant a tree with us.'],
            ['Charity run', $sport, 20, 'fr-run', 'Five kilometres through the city, open to all ages.'],
            ['Shared dinner', $community, 30, 'fr-meal', 'An evening meal for families in need.'],
        ] as [$title, $category, $days, $art, $text]) {
            Models\FundraisingEvent::create(['title' => $title, 'fundraising_event_category_id' => $category, 'starts_at' => now()->addDays($days)->setTime(9, 0), 'image' => $this->picture($art), 'details' => "<p>{$text}</p><p>Demo event.</p>"]);
        }
    }

    private function picture(string $art): string
    {
        Storage::disk('public')->put($path = 'fundraising/'.Art::name($art), Art::read($art));

        return $path;
    }
}
