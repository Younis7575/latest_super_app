<?php

namespace Tests\Feature;

use App\Models;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class MiniAppsTest extends TestCase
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

    /** The way ApiMethod.post sends it: JSON text without a JSON header. */
    private function plain(string $url, array $body)
    {
        return $this->call('POST', $url, [], [], [], $this->transformHeadersToServerVars(['Content-Type' => 'text/plain', 'Accept' => 'application/json'] + $this->defaultHeaders), json_encode($body));
    }

    public function test_cinema_seats_cannot_be_sold_twice(): void
    {
        $c = $this->getJson('/api/getcategories/10')->assertOk()->assertJsonCount(2, 'data')->json('data.0.id');
        $this->getJson("/api/getmovies/{$c}")->assertOk()->assertJsonPath('data.0.categories_id', $c);
        $m = $this->getJson('/api/movies')->assertJsonCount(3, 'data')->assertJsonStructure(['data' => [['rooms' => ['name']]]])->json('data.0');
        $this->getJson('/api/chairs')->assertJsonCount(40, 'data');
        $body = ['movie_id' => $m['id'], 'session' => '18:00', 'history' => '26 Dec', 'chair' => 'A1,A2', 'room_id' => 99, 'user_id' => 1];
        $this->post('/api/tickets', $body, ['Accept' => 'application/json'])->assertStatus(401);
        $this->as('customer@superapp.test')->post('/api/tickets', $body)->assertOk();
        $this->as('driver@gmail.com')->post('/api/tickets', ['chair' => 'A3,A2'] + $body, ['Accept' => 'application/json'])->assertStatus(400);
        $this->assertSame(1, Models\MovieTicket::count());
        $this->assertSame(2, Models\MovieTicketSeat::count());
        $this->post('/api/tickets', ['session' => '21:00'] + $body)->assertOk();
        $this->post('/api/tickets', ['chair' => 'Z9'] + $body, ['Accept' => 'application/json'])->assertStatus(422);
        $mine = User::where('email', 'customer@superapp.test')->value('id');
        // Whatever number is in the address, you only see your own tickets.
        $this->getJson("/api/tickets/history/{$mine}")->assertJsonCount(1, 'data')->assertJsonPath('data.0.session.name', '21:00');
    }

    public function test_books_and_pictures(): void
    {
        $c = $this->getJson('/api/getcategories/24')->assertOk()->json('data.1.id');
        $this->getJson("/api/ebooks/categories/get/{$c}")->assertJsonCount(2, 'data');
        $b = $this->getJson('/api/ebooks/get')->assertJsonCount(3, 'data')->json('data.0');
        $this->get('/assets/uploads/ebooks/poster/'.$b['poster'])->assertOk()->assertHeader('content-type', 'image/png');
        $this->get('/assets/uploads/movies/none')->assertOk();
        $this->get('/assets/uploads/other/x.png')->assertNotFound();
        $this->get('/assets/uploads/movies/..%2F..%2F.env')->assertNotFound();
        $this->getJson('/api/getcategories/5')->assertNotFound();
    }

    public function test_posts_likes_comments_and_votes(): void
    {
        $me = User::where('email', 'customer@superapp.test')->first();
        $other = User::where('email', 'driver@gmail.com')->first();
        $this->getJson('/api/all_user_posts/get')->assertOk()->assertJsonCount(3, 'data')->assertJsonPath('data.0.hot_unhot', null);
        $this->plain('/api/like_posts/store', ['post_id' => 1])->assertStatus(401)->assertJsonStructure(['message' => ['error']]);

        $file = fn () => ['image' => UploadedFile::fake()->image('a.jpg')];
        $id = $this->as($me->email)->post('/api/social_posts/store', ['user_id' => $other->id, 'title' => 'Hello'] + $file())->assertOk()->assertJsonPath('data.user_id', (string) $me->id)->json('data.id');
        $this->post('/api/real_posts/store', ['title' => 'R'] + $file())->assertOk()->assertJsonPath('data.type', 2);
        $this->post('/api/stories_posts/store', ['title' => 'S'] + $file())->assertOk();
        $this->post('/api/social_posts/store', ['title' => 'bad'], ['Accept' => 'application/json'])->assertStatus(422)->assertJsonStructure(['message' => ['error' => [0]]]);
        $this->getJson("/api/real_posts/get/{$me->id}")->assertJsonStructure(['data' => ['current_page', 'links', 'data' => [['image']]]]);
        $this->assertGreaterThan(0, count($this->getJson("/api/stories_posts/get/{$me->id}")->json('data')));

        $this->as($other->email)->plain('/api/like_posts/store', ['post_id' => (string) $id, 'user_id' => '1'])->assertOk();
        $this->plain('/api/like_posts/store', ['post_id' => $id])->assertOk()->assertJsonPath('data.total_like', 1);
        $this->plain('/api/comment_posts/store', ['post_id' => $id, 'comment' => 'Nice'])->assertOk()->assertJsonPath('data.user_id', (string) $other->id);
        $this->getJson("/api/comments/get/{$id}")->assertJsonPath('data.0.comment', 'Nice')->assertJsonPath('data.0.post_id', $id);
        $this->post('/api/dislike_hotposts/store', ['post_id' => $id])->assertOk();
        $this->getJson('/api/all_user_posts/get')->assertJsonFragment(['id' => $id, 'hot_unhot' => 0]);
        $this->plain('/api/dislike_posts/store', ['post_id' => $id])->assertJsonPath('data.total_like', 0);

        $this->plain("/api/stories_posts/update/{$id}", ['title' => 'Taken over'])->assertStatus(404);
        $this->as($me->email)->plain("/api/stories_posts/update/{$id}", ['title' => 'New'])->assertOk()->assertJsonPath('data.title', 'New');
    }

    public function test_doctor_and_lawyer_can_register_and_sign_in(): void
    {
        $this->post('/api/savetoken', ['token' => 'x'])->assertJsonPath('success', 1);
        $doctor = ['name' => 'Doc', 'email' => 'doc@example.test', 'phone' => '+92300555', 'password' => 'secret123', 'token' => 'x', 'profile_pic' => base64_encode(UploadedFile::fake()->image('p.png')->getContent())];
        $this->post('/api/doctorregister', $doctor)->assertOk()->assertJsonPath('success', 1);
        $this->post('/api/doctorregister', $doctor)->assertOk()->assertJsonPath('success', 0);
        $this->post('/api/lawyers/register', ['first_name' => 'L', 'last_name' => 'W', 'email' => 'law@example.test', 'phone' => '+92300556', 'password' => 'secret123', 'password_confirmation' => 'secret123', 'login_as' => 'lawyer'])->assertOk();
        foreach (['doc' => 'doctor', 'law' => 'lawyer'] as $who => $type) {
            $this->postJson('/api/login', ['email' => "{$who}@example.test", 'password' => 'secret123'])->assertOk()->assertJsonPath('user.type', $type);
        }
        $this->assertStringEndsWith('.png', User::where('email', 'doc@example.test')->value('photo'));
    }

    public function test_movies_series_and_saved_list(): void
    {
        $home = $this->post('/api/fetchHomePageData')->assertOk()->assertJsonPath('status', true)->assertJsonCount(4, 'featured')->assertJsonCount(2, 'category')->json();
        $series = collect($home['featured'])->firstWhere('content_type', 2);
        $film = collect($home['featured'])->firstWhere('title', 'Space Trip');
        $this->assertNull($film['seasons']);
        $this->assertCount(2, $series['seasons'][0]['episodes']);
        $this->post('/api/fetchContentByCategory', ['category_id' => $home['category'][0]['id'], 'start' => '0', 'limit' => '15'])->assertJsonCount(2, 'data');
        $this->post('/api/fetchContentByCategory', ['category_id' => $home['category'][0]['id'], 'start' => '2', 'limit' => '15'])->assertJsonCount(0, 'data');
        $this->post('/api/fetchMoreLikeContent', ['content_id' => $film['id']])->assertJsonCount(1, 'data')->assertJsonPath('data.0.title', 'Night City');
        $this->post('/api/searchContent', ['keyword' => 'pic', 'content_type' => '0', 'category_id' => '0'])->assertJsonCount(1, 'data');
        $this->post('/api/viewContent', ['content_type' => '2', 'content_id' => $series['seasons'][0]['episodes'][1]['id']])->assertOk();
        $this->post('/api/fetchContentById', ['content_id' => $series['id']])->assertJsonPath('data.seasons.0.episodes.1.views_count', 1);

        $this->post('/api/fetchSavedContent', [], ['Accept' => 'application/json'])->assertStatus(401);
        $this->as('customer@superapp.test')->post('/api/updateSavedContent', ['item_id' => $film['id'], 'type' => 'movie', 'user_id' => 1])->assertOk();
        $this->post('/api/fetchSavedContent', ['start' => 0, 'limit' => 15])->assertJsonPath('data.0.id', $film['id']);
        $this->post('/api/updateSavedContent', ['item_id' => $film['id']])->assertOk();
        $this->post('/api/fetchSavedContent')->assertJsonCount(0, 'data');
    }
}
