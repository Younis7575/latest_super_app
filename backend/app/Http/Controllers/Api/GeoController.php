<?php

namespace App\Http\Controllers\Api;

use App\Models\Setting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Sleep;
use Throwable;

/**
 * Addresses and routes from OpenStreetMap. The servers can be changed in the admin panel (Settings, Maps):
 * the public ones are free but only meant for light use, so each gets at most one question a second from us
 * and every answer is kept.
 */
class GeoController extends ApiController
{
    /** setting => public server */
    private const SERVERS = [
        'map_address_url' => 'https://nominatim.openstreetmap.org',
        'map_search_url' => 'https://photon.komoot.io',
        'map_route_url' => 'https://router.project-osrm.org',
    ];

    public function forward(Request $r)
    {
        $d = $r->validate(['lat' => 'required|numeric|between:-90,90', 'lng' => 'required|numeric|between:-180,180']);
        $x = $this->osm('reverse', ['lat' => round($d['lat'], 5), 'lon' => round($d['lng'], 5)]);

        return ['data' => isset($x['lat']) ? [$this->place($x)] : []];
    }

    /** Suggestions while typing. Nominatim forbids that use, so these come from Photon (same OpenStreetMap data). */
    public function reserve(Request $r)
    {
        $d = $r->validate(['keyword' => 'required|string|max:200', 'location' => 'nullable|string|max:60']);
        $query = ['q' => trim($d['keyword']), 'limit' => 8, 'lang' => 'en'];
        // Nearby places first. A rough position (about 10 km) is enough for that.
        if (preg_match('/^(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)$/', $d['location'] ?? '', $at) && abs($at[1]) <= 90 && abs($at[2]) <= 180) {
            $query += ['lat' => round($at[1], 1), 'lon' => round($at[2], 1)];
        }

        return ['data' => $this->photon('api/', $query)];
    }

    /** Named places around a point. */
    public function nearby(Request $r)
    {
        $d = $r->validate(['lat' => 'required|numeric|between:-90,90', 'lng' => 'required|numeric|between:-180,180']);

        return ['data' => $this->photon('reverse', ['lat' => round($d['lat'], 4), 'lon' => round($d['lng'], 4), 'radius' => 0.15, 'limit' => 15, 'lang' => 'en'])
            ->filter(fn ($x) => $x['name'] !== '')->unique('name')->values()];
    }

    /** The driving route between two places, as a list of [lat, lng]. Empty when there is none. */
    public function route(Request $r)
    {
        $d = $r->validate([
            'from_lat' => 'required|numeric|between:-90,90', 'from_lng' => 'required|numeric|between:-180,180',
            'to_lat' => 'required|numeric|between:-90,90', 'to_lng' => 'required|numeric|between:-180,180',
        ]);
        $path = sprintf('route/v1/driving/%.4F,%.4F;%.4F,%.4F', $d['from_lng'], $d['from_lat'], $d['to_lng'], $d['to_lat']);
        $x = $this->ask('map_route_url', $path, ['overview' => 'full', 'geometries' => 'geojson']);

        return ['data' => array_map(fn ($p) => [$p[1], $p[0]], $x['routes'][0]['geometry']['coordinates'] ?? [])];
    }

    public function details(Request $r)
    {
        $d = $r->validate(['place_id' => ['required', 'regex:/^[NWR]\d+$/']]);
        $x = $this->osm('lookup', ['osm_ids' => $d['place_id']])[0] ?? null;
        abort_unless($x, 400, 'Place not found');

        return $this->place($x);
    }

    /** The app asks us to call Google for it; only Google Maps addresses are allowed through. */
    public function redirect(Request $r)
    {
        $url = str_replace(';', '&', (string) $r->query('endpoint'));
        $parts = parse_url($url) ?: [];
        abort_unless(($parts['scheme'] ?? '') === 'https' && ($parts['host'] ?? '') === 'maps.googleapis.com' && ! isset($parts['port'], $parts['user']) && str_starts_with($parts['path'] ?? '', '/maps/api/'), 400, 'Address not allowed');
        parse_str($parts['query'] ?? '', $query);
        $query['key'] = Setting::get('google_maps_key');
        abort_if(blank($query['key']), 400, 'Google Maps key is not set');

        return Http::timeout(10)->withoutRedirecting()->get('https://maps.googleapis.com'.$parts['path'], $query)->json();
    }

    private function photon(string $path, array $query)
    {
        return collect($this->ask('map_search_url', $path, $query)['features'] ?? [])->map(function ($x) {
            $p = $x['properties'];
            $name = $p['name'] ?? trim(($p['housenumber'] ?? '').' '.($p['street'] ?? ''));
            $line = [$name, $p['street'] ?? '', $p['district'] ?? '', $p['city'] ?? '', $p['state'] ?? '', $p['country'] ?? ''];

            return $this->place([
                'osm_type' => $p['osm_type'] ?? 'N', 'osm_id' => $p['osm_id'] ?? 0, 'name' => $name,
                'display_name' => collect($line)->filter()->unique()->implode(', '),
                'lat' => $x['geometry']['coordinates'][1], 'lon' => $x['geometry']['coordinates'][0],
                'address' => [
                    'country' => $p['country'] ?? '', 'country_code' => $p['countrycode'] ?? '', 'postcode' => $p['postcode'] ?? '', 'city' => $p['city'] ?? null,
                    'suburb' => $p['district'] ?? '', 'state' => $p['state'] ?? '', 'county' => $p['county'] ?? '',
                ],
            ]);
        })->values();
    }

    private function osm(string $path, array $query): array
    {
        return $this->ask('map_address_url', $path, $query + ['format' => 'jsonv2', 'addressdetails' => 1]);
    }

    private function ask(string $setting, string $path, array $query): array
    {
        $server = rtrim(Setting::get($setting) ?: self::SERVERS[$setting], '/');
        try {
            return Cache::remember('geo-'.md5($server.$path.json_encode($query)), now()->addDays(7), function () use ($setting, $server, $path, $query) {
                if ($server === self::SERVERS[$setting]) {
                    $this->waitForTurn($setting);
                }

                return Http::timeout(8)->withHeaders(['User-Agent' => 'SuperAppBackend/1.0', 'Accept-Language' => 'en'])
                    ->get("{$server}/{$path}", $query)->throw()->json() ?? [];
            });
        } catch (Throwable) {
            abort(400, 'The map service is not available right now');
        }
    }

    /** One question a second for all users together: the rule of the public servers. */
    private function waitForTurn(string $setting): void
    {
        Cache::lock("geo-turn-{$setting}", 5)->block(4, function () use ($setting) {
            $wait = Cache::get("geo-last-{$setting}", 0) + 1.1 - microtime(true);
            if ($wait > 0) {
                Sleep::usleep((int) ($wait * 1e6));
            }
            Cache::put("geo-last-{$setting}", microtime(true), 60);
        });
    }

    /** Google-like shape, which is what the app's Address model reads. */
    private function place(array $x): array
    {
        $a = $x['address'] ?? [];
        $city = $a['city'] ?? $a['town'] ?? $a['village'] ?? $a['county'] ?? '';
        $part = fn ($long, $type, $short = null) => ['long_name' => (string) $long, 'short_name' => (string) ($short ?? $long), 'types' => [$type]];

        return [
            'place_id' => strtoupper($x['osm_type'][0] ?? 'N').($x['osm_id'] ?? 0),
            'name' => ($x['name'] ?? '') ?: explode(',', $x['display_name'])[0],
            'formatted_address' => $x['display_name'],
            'geometry' => ['location' => ['lat' => (float) $x['lat'], 'lng' => (float) $x['lon']]],
            'country' => $a['country'] ?? '', 'country_code' => strtoupper($a['country_code'] ?? ''), 'postal_code' => $a['postcode'] ?? '',
            'locality' => $city, 'sublocality' => $a['suburb'] ?? '', 'administrative_area_level_1' => $a['state'] ?? '', 'administrative_area_level_2' => $a['county'] ?? '',
            'address_components' => [
                $part($a['country'] ?? '', 'country', strtoupper($a['country_code'] ?? '')), $part($a['postcode'] ?? '', 'postal_code'), $part($city, 'locality'),
                $part($a['suburb'] ?? '', 'sublocality'), $part($a['state'] ?? '', 'administrative_area_level_1'), $part($a['county'] ?? '', 'administrative_area_level_2'),
            ],
        ];
    }
}
