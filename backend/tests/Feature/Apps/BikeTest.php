<?php

namespace Tests\Feature\Apps;

use App\Models\BikeBike;
use App\Models\BikeRental;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class BikeTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        cache()->flush();
    }

    public function call($method, $uri, $parameters = [], $cookies = [], $files = [], $server = [], $content = null)
    {
        $this->app['auth']->forgetGuards();

        return parent::call($method, $uri, $parameters, $cookies, $files, $server, $content);
    }

    private function as(string $email): static
    {
        return $this->withToken(User::where('email', $email)->first()->createToken('t')->plainTextToken);
    }

    public function test_lists_have_the_types_the_app_needs(): void
    {
        $b = $this->getJson('/api/cars_List')->assertOk()->assertJsonCount(5)->json('0');
        foreach (['id', 'sit_number', 'rent_price', 'owner_id', 'rent_status'] as $k) {
            $this->assertIsInt($b[$k], $k);
        }
        foreach (['car_name', 'car_model', 'car_type', 'car_color', 'car_buy_date', 'car_details', 'car_number', 'car_owner_name', 'car_pic', 'created_at', 'updated_at'] as $k) {
            $this->assertIsString($b[$k], $k);
        }
        $this->assertNull($b['rentor_id']);
        $this->assertStringStartsWith('http', $b['car_pic']);
        $this->getJson("/api/single_bike_details_view/{$b['id']}")->assertOk()->assertJsonPath('id', $b['id']);
        $this->postJson('/api/Search_bikes_result', ['search_query' => 'mountain'])->assertOk()->assertJsonPath('message', null)->assertJsonCount(1, 'data');
        $this->postJson('/api/Search_bikes_result', ['search_query' => '%'])->assertOk()->assertJsonCount(0, 'data')->assertJsonPath('message', 'No bikes found');
    }

    public function test_private_calls_need_a_login(): void
    {
        $id = BikeBike::value('id');
        $this->postJson('/api/rental/add-bike', ['car_name' => 'x', 'rent_price' => '5'])->assertStatus(401);
        $this->postJson('/api/bike/rent', ['bike_id' => $id, 'rental_start_date' => '2'])->assertStatus(401);
        $this->postJson('/api/bike/favoriteOrRemove', ['bike_id' => $id])->assertStatus(401);
        $this->getJson('/api/bike/rentedbyme/1')->assertStatus(401);
        $this->getJson('/api/user/1/favorites')->assertStatus(401);
        $this->assertSame(0, BikeRental::count());
    }

    public function test_a_bike_is_added_for_the_signed_in_user_only(): void
    {
        $me = User::where('email', 'customer@superapp.test')->first();
        $body = ['car_name' => 'My bike', 'car_model' => 'X', 'car_type' => 'City', 'sit_number' => '1', 'car_color' => 'Red', 'car_buy_date' => '2026', 'car_details' => 'd', 'car_number' => '1', 'rent_price' => '12', 'car_owner_name' => 'Me', 'rent_status' => '0', 'image_path' => '/data/x.jpg', 'owner_id' => 1, 'car_owner_id' => 1];
        $this->as('customer@superapp.test')->postJson('/api/rental/add-bike', $body)->assertOk()->assertJsonPath('data.rent_price', '12')->assertJsonPath('data.sit_number', '1')->assertJsonPath('data.owner_id', (string) $me->id);
        $this->postJson('/api/rental/add-bike', ['rent_price' => '-1'] + $body)->assertStatus(422);
        $this->postJson('/api/bike/rent', ['bike_id' => (string) BikeBike::max('id'), 'rental_start_date' => '1'])->assertStatus(400);
    }

    public function test_the_same_days_cannot_be_rented_twice(): void
    {
        $bike = BikeBike::where('name', 'City bike')->first();
        $wallet = User::where('email', 'customer@superapp.test')->first()->wallet;
        $this->as('customer@superapp.test')->postJson('/api/bike/rent', ['bike_id' => (string) $bike->id, 'rental_start_date' => '3', 'user_id' => 1, 'total' => 0])
            ->assertOk()->assertJsonPath('rental.rental_end_date', today()->addDays(2)->toDateString())->assertJsonPath('rental.bike_id', (string) $bike->id);
        $this->assertSame(18, BikeRental::first()->total);
        $this->assertEquals($wallet->balance, $wallet->fresh()->balance);
        $this->getJson("/api/single_bike_details_view/{$bike->id}")->assertJsonPath('rent_status', 1);

        $this->as('vendor@superapp.test');
        foreach (['1', today()->addDays(2)->toDateString()] as $start) {
            $this->postJson('/api/bike/rent', ['bike_id' => $bike->id, 'rental_start_date' => $start])->assertStatus(409);
        }
        $this->postJson('/api/bike/rent', ['bike_id' => $bike->id, 'rental_start_date' => today()->addDays(3)->toDateString()])->assertOk();
        foreach (['0', '500', 'soon', '2020-01-01'] as $bad) {
            $this->postJson('/api/bike/rent', ['bike_id' => $bike->id, 'rental_start_date' => $bad])->assertStatus(422);
        }
        // Someone else's number in the address still shows only your own.
        $r = $this->getJson('/api/bike/rentedbyme/'.$wallet->user_id)->assertOk()->assertJsonCount(1, 'rented_bikes')->json('rented_bikes.0');
        $this->assertSame(User::where('email', 'vendor@superapp.test')->value('id'), $r['user_id']);
        $this->assertSame($bike->id, $r['bike']['id']);
    }

    public function test_favourites_switch_on_and_off(): void
    {
        $id = BikeBike::value('id');
        $this->as('customer@superapp.test')->postJson('/api/bike/favoriteOrRemove', ['bike_id' => (string) $id])->assertOk()->assertJsonPath('favorite.bike_id', (string) $id);
        $this->getJson('/api/user/999/favorites')->assertOk()->assertJsonPath('total_favorites', 1)->assertJsonPath('user_id.email', 'customer@superapp.test')->assertJsonPath('favorites.0.bike.id', $id);
        $this->postJson('/api/bike/favoriteOrRemove', ['bike_id' => (string) $id])->assertOk()->assertJsonMissingPath('favorite');
        $this->getJson('/api/user/999/favorites')->assertJsonPath('total_favorites', 0);
    }
}
