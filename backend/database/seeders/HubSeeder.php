<?php

namespace Database\Seeders;

use App\Models\HubApp;
use App\Models\HubMessage;
use App\Models\User;
use App\Models\Vendor;
use App\Models\VendorType;
use Illuminate\Database\Seeder;

/** Apps 40-75 with their categories; the entries themselves are examples, apart from games, lessons, tools and the like. */
class HubSeeder extends Seeder
{
    /** These need their entries to work at all. */
    private const CONTENT = ['game', 'lingo', 'ai', 'planner', 'mood', 'courier'];

    public function run(): void
    {
        $demo = config('demo.enabled');
        $sort = (int) VendorType::max('sort');
        $at = Vendor::whereNotNull('latitude')->first();
        [$lat, $lng] = [(float) ($at?->latitude ?? 31.5204), (float) ($at?->longitude ?? 74.3587)];
        $seller = $demo ? User::firstOrCreate(['email' => 'seller@superapp.test'], ['name' => 'Demo Seller', 'phone' => '+923000000075', 'role' => 'client', 'password' => config('demo.password') ?? throw new \RuntimeException('Set DEMO_PASSWORD'), 'country_code' => 'PK']) : null;

        foreach (require __DIR__.'/data/hub.php' as $slug => $a) {
            $type = VendorType::firstOrCreate(['slug' => $slug], ['name' => $a['name'], 'color' => $a['color'], 'description' => $a['line'], 'logo' => 'demo/'.Art::name("app-{$slug}"), 'sort' => ++$sort, 'has_banners' => false]);
            $app = HubApp::firstOrCreate(['vendor_type_id' => $type->id], [
                'kind' => $a['kind'], 'style' => $a['style'], 'accent' => $a['accent'], 'dark' => $a['dark'] ?? false, 'tagline' => $a['tagline'], 'config' => $a['config'] ?? [], 'fields' => $a['fields'] ?? [],
            ]);
            if (! $app->wasRecentlyCreated) {
                continue;
            }
            $n = 0;
            foreach ($a['items'] as $name => $items) {
                $group = $app->groups()->create(['name' => $name, 'sort' => $app->groups()->count()]);
                if (! $demo && ! in_array($a['kind'], self::CONTENT, true)) {
                    continue;
                }
                foreach ($items as $row) {
                    [, $title, $subtitle, $price] = $row;
                    $more = $row[4] ?? [];
                    $meta = $row[5] ?? [];
                    if (isset($a['hours'])) {
                        $meta += ['open' => $a['hours'][0], 'close' => $a['hours'][1], 'step' => $a['hours'][2]];
                    }
                    $starts = isset($more['starts']) ? now()->addDays($more['starts'][0])->setTime($more['starts'][1], 0) : null;
                    $ends = $starts ? $starts->copy()->addHours($more['hours']) : (isset($more['ends']) ? now()->addDays($more['ends'])->setTime(21, 0) : null);
                    $place = in_array($a['kind'], ['hourly', 'stay', 'property', 'classified'], true) ? ['lat' => $lat + sin($n * 2.4) * .03, 'lng' => $lng + cos($n * 2.4) * .03] : [];
                    $app->items()->create(array_diff_key($more, ['starts' => 1, 'ends' => 1, 'hours' => 1]) + $place + [
                        'hub_group_id' => $group->id, 'user_id' => ($a['seller'] ?? false) ? $seller?->id : null, 'title' => $title, 'subtitle' => $subtitle, 'description' => $a['text'], 'price' => $price,
                        'photo' => 'demo/'.Art::name("hub-{$slug}-{$n}"), 'meta' => $meta, 'starts_at' => $starts, 'ends_at' => $ends, 'sort' => $n++,
                    ]);
                }
            }
            if ($seller) {
                $app->members()->create(['user_id' => $seller->id, 'name' => $seller->name, 'phone' => $seller->phone, 'business' => 'Demo Shop', 'partner' => $app->allows('partner') ? 'approved' : null]);
            }
            if ($a['kind'] === 'chat' && $customer = User::where('email', 'customer@superapp.test')->first()) {
                HubMessage::create(['hub_app_id' => $app->id, 'from_id' => $seller->id, 'to_id' => $customer->id, 'body' => 'Hello! This is the demo seller. Write me something.']);
            }
        }
    }
}
