<?php

namespace Tests\Feature\Apps;

use App\Filament\Resources\FeedPostResource\Pages\ManageFeedPosts;
use App\Models\FeedPost;
use App\Models\User;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class FeedTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        FeedPost::query()->delete(); // demo rows, when other tests have seeded them
    }

    private function user(string $n): User
    {
        return User::create(['name' => "User {$n}", 'email' => "{$n}@feed.test", 'password' => 'password', 'role' => 'client'])->fresh();
    }

    public function test_posts_are_shared_and_marks_belong_to_each_user(): void
    {
        [$a, $b] = [$this->user('a'), $this->user('b')];
        $url = '/api/feed/twitter/posts';
        $this->postJson($url, ['description' => 'x'])->assertUnauthorized();
        $this->actingAs($a, 'sanctum');
        $this->postJson($url, [])->assertUnprocessable();
        $this->postJson($url, ['description' => 'x', 'imageURL' => 'javascript:alert(1)'])->assertUnprocessable();
        $id = $this->postJson($url, ['userShortName' => '', 'userLongName' => 'Hello', 'description' => 'First', 'imageURL' => ''])->assertCreated()->json('tweetId');
        $this->putJson("$url/$id", ['isLiked' => true, 'isFavorited' => true])->assertOk();
        $this->putJson("$url/$id", ['isLiked' => true])->assertOk();

        $this->actingAs($b, 'sanctum');
        $this->putJson("$url/$id", ['isLiked' => true, 'isRetweeted' => true])->assertOk();
        $reply = $this->postJson($url, ['description' => 'Answer', 'linkedTweetId' => $id])->assertCreated()->json('tweetId');
        $this->postJson($url, ['description' => 'Deeper', 'linkedTweetId' => $reply])->assertCreated();
        $this->postJson('/api/feed/instagram/posts', ['description' => 'x', 'linkedTweetId' => $id])->assertNotFound();
        $d = $this->getJson($url)->assertOk()->assertJsonCount(3, 'data')->json('data');
        $this->assertSame([$id, $reply], [$d[0]['tweetId'], $d[1]['tweetId']]);
        $this->assertSame(['User a', 2, 1, 1, 1, 1, 0], [$d[0]['userShortName'], $d[0]['numLikes'], $d[0]['numRetweets'], $d[0]['numComments'], $d[0]['isLiked'], $d[0]['isRetweeted'], $d[0]['isFavorited']]);
        $this->assertSame($id, $d[1]['linkedTweetId']);
        $this->putJson("$url/$id", ['isLiked' => false])->assertOk();
        $this->getJson($url)->assertJsonPath('data.0.numLikes', 1)->assertJsonPath('data.0.isLiked', 0);
        $this->getJson('/api/feed/instagram/posts')->assertJsonCount(0, 'data');
        $this->getJson('/api/feed/other/posts')->assertNotFound();
    }

    public function test_reddit_votes_and_a_post_from_the_admin_panel(): void
    {
        $this->actingAs(User::create(['name' => 'Admin', 'email' => 'admin@feed.test', 'password' => 'password', 'role' => 'admin'])->fresh());
        Livewire::test(ManageFeedPosts::class)->callAction('create', ['app' => 'reddit', 'short_name' => 'team', 'body' => 'Topic'])->assertHasNoActionErrors();
        $post = FeedPost::sole();
        Livewire::test(ManageFeedPosts::class)->callAction(TestAction::make('edit')->table($post), ['body' => 'New topic'])->assertHasNoActionErrors();
        $this->actingAs($this->user('a'), 'sanctum')->putJson("/api/feed/reddit/posts/{$post->id}", ['isLiked' => false, 'isDownvoted' => true])->assertOk();
        $this->getJson('/api/feed/reddit/posts')->assertJsonPath('data.0.description', 'New topic')->assertJsonPath('data.0.numDownvotes', 1)->assertJsonPath('data.0.isDownvoted', 1);
    }

    public function test_hiding_deletes_only_ones_own_posts(): void
    {
        [$a, $b] = [$this->user('a'), $this->user('b')];
        $url = '/api/feed/instagram/posts';
        $post = FeedPost::create(['app' => 'instagram', 'user_id' => $a->id, 'short_name' => 'a', 'body' => 'x']);
        $this->actingAs($b, 'sanctum')->deleteJson("$url/{$post->id}")->assertOk();
        $this->getJson($url)->assertJsonCount(0, 'data');
        $this->actingAs($a, 'sanctum')->getJson($url)->assertJsonCount(1, 'data');
        $post->update(['is_active' => false]);
        $this->getJson($url)->assertJsonCount(0, 'data');
        $this->deleteJson("$url/{$post->id}")->assertOk();
        $this->assertModelMissing($post);
    }
}
