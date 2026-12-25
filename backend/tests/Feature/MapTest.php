<?php

namespace Tests\Feature;

use App\Models\Setting;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Sleep;
use Tests\TestCase;

class MapTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    private const ROUTE = '/api/geocoder/route?from_lat=31.52&from_lng=74.35&to_lat=31.55&to_lng=74.34';

    protected function setUp(): void
    {
        parent::setUp();
        Sleep::fake();
        Http::preventStrayRequests();
    }

    public function test_route_is_turned_into_lat_lng_and_kept(): void
    {
        Http::fake(['router.project-osrm.org/*' => Http::response(['routes' => [['geometry' => ['coordinates' => [[74.35, 31.52], [74.34, 31.55]]]]]])]);
        $this->getJson(self::ROUTE)->assertOk()->assertExactJson(['data' => [[31.52, 74.35], [31.55, 74.34]]]);
        $this->getJson(self::ROUTE)->assertOk();
        Http::assertSentCount(1);
        Http::assertSent(fn ($q) => str_contains($q->url(), '/route/v1/driving/74.3500,31.5200;74.3400,31.5500'));
    }

    public function test_public_servers_get_one_question_a_second_and_own_servers_do_not_wait(): void
    {
        Http::fake(['*' => Http::response(['routes' => []])]);
        $this->getJson(self::ROUTE)->assertOk()->assertExactJson(['data' => []]);
        Sleep::assertSleptTimes(0);
        $this->getJson(self::ROUTE.'1')->assertOk();
        Sleep::assertSleptTimes(1);

        Setting::updateOrCreate(['key' => 'map_route_url'], ['value' => 'https://routes.example.com/', 'label' => 'x', 'group' => 'Maps']);
        $this->getJson(self::ROUTE.'2')->assertOk();
        Sleep::assertSleptTimes(1);
        Http::assertSent(fn ($q) => str_starts_with($q->url(), 'https://routes.example.com/route/v1/driving/'));
    }

    public function test_suggestions_come_from_photon_with_a_rough_position(): void
    {
        Http::fake(['photon.komoot.io/*' => Http::response(['features' => [[
            'properties' => ['osm_type' => 'W', 'osm_id' => 9, 'name' => 'Liberty Market', 'district' => 'Gulberg', 'city' => 'Lahore', 'country' => 'Pakistan', 'countrycode' => 'PK'],
            'geometry' => ['coordinates' => [74.34, 31.51]],
        ]]])]);
        $this->getJson('/api/geocoder/2/reserve?keyword=liberty&location=31.52841,74.35272')->assertOk()
            ->assertJsonPath('data.0.place_id', 'W9')->assertJsonPath('data.0.formatted_address', 'Liberty Market, Gulberg, Lahore, Pakistan')
            ->assertJsonPath('data.0.geometry.location.lat', 31.51)->assertJsonPath('data.0.country_code', 'PK');
        Http::assertSent(fn ($q) => $q['lat'] == 31.5 && $q['lon'] == 74.4);
    }

    public function test_nearby_places_have_names_and_no_repeats(): void
    {
        $place = fn ($name) => ['properties' => array_filter(['osm_type' => 'N', 'osm_id' => 1, 'name' => $name]), 'geometry' => ['coordinates' => [74.34, 31.51]]];
        Http::fake(['photon.komoot.io/reverse*' => Http::response(['features' => [$place('Bank'), $place(''), $place('Bank'), $place('Cafe')]])]);
        $this->getJson('/api/geocoder/nearby?lat=31.51&lng=74.34')->assertOk()->assertJsonCount(2, 'data')->assertJsonPath('data.1.name', 'Cafe');
    }

    public function test_a_service_that_is_down_gives_a_clear_answer(): void
    {
        Http::fake(['*' => Http::response('', 503)]);
        $this->getJson(self::ROUTE)->assertStatus(400)->assertJsonPath('message', 'The map service is not available right now');
        $this->getJson(str_replace('31.52&', '99&', self::ROUTE))->assertStatus(422);
    }
}
