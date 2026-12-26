<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Controller;
use App\Models\FeedMark;
use App\Models\FeedPost;
use App\Support\Present;
use Illuminate\Http\Request;

/** Twitter, Instagram and Reddit mini apps. Field names are the ones the app stored on the phone before. */
class FeedController extends Controller
{
    public function index(Request $r, string $app)
    {
        $me = $r->user('sanctum')?->id ?? 0;
        $visible = fn () => FeedPost::with('user:id,photo')->where('app', $app)->where('is_active', true)
            ->whereDoesntHave('marks', fn ($q) => $q->where('user_id', $me)->where('kind', 'hide'))
            ->withCount([
                'replies as replies_count' => fn ($q) => $q->where('is_active', true),
                'marks as likes_count' => fn ($q) => $q->where('kind', 'like'),
                'marks as downs_count' => fn ($q) => $q->where('kind', 'down'),
                'marks as reposts_count' => fn ($q) => $q->where('kind', 'repost'),
            ]);
        $posts = $visible()->whereNull('parent_id')->latest('id')->limit(100)->get();
        // Oldest first, so that an answer always comes after what it answers.
        $replies = $visible()->whereIn('root_id', $posts->pluck('id'))->oldest('id')->limit(1000)->get();
        $all = $posts->concat($replies);
        $mine = FeedMark::where('user_id', $me)->whereIn('feed_post_id', $all->pluck('id'))->get()->groupBy('feed_post_id')->map(fn ($m) => $m->pluck('kind')->all());

        return ['data' => $all->map(fn (FeedPost $p) => [
            'tweetId' => $p->id, 'linkedTweetId' => $p->parent_id, 'userShortName' => $p->short_name, 'userLongName' => $p->long_name,
            'userPhoto' => $p->user?->photo ? Present::image($p->user->photo) : '',
            'timeString' => $p->created_at->utc()->toIso8601ZuluString(), 'description' => $p->body, 'imageURL' => $p->image_url === '' || str_starts_with($p->image_url, 'http') ? $p->image_url : asset($p->image_url),
            'numComments' => $p->replies_count, 'numRetweets' => $p->reposts_count, 'numLikes' => $p->likes_count, 'numDownvotes' => $p->downs_count,
            'isFavorited' => (int) in_array('save', $mine[$p->id] ?? []),
            'isLiked' => (int) in_array('like', $mine[$p->id] ?? []),
            'isDownvoted' => (int) in_array('down', $mine[$p->id] ?? []),
            'isRetweeted' => (int) in_array('repost', $mine[$p->id] ?? []),
        ])->values()];
    }

    public function store(Request $r, string $app)
    {
        $d = $r->validate([
            'userShortName' => 'nullable|string|max:60', 'userLongName' => 'nullable|string|max:200',
            'description' => 'required_without:imageURL|nullable|string|max:2000',
            'imageURL' => 'nullable|url:http,https|max:1000', 'linkedTweetId' => 'nullable|integer',
        ], ['description.required_without' => 'Please write something first.', 'imageURL.url' => 'The picture link is not valid.']);
        $parent = empty($d['linkedTweetId']) ? null : FeedPost::where('app', $app)->where('is_active', true)->findOrFail($d['linkedTweetId']);
        $post = FeedPost::create([
            'app' => $app, 'user_id' => $r->user()->id, 'parent_id' => $parent?->id, 'root_id' => $parent ? ($parent->root_id ?? $parent->id) : null,
            'short_name' => ($d['userShortName'] ?? '') ?: mb_substr($r->user()->name, 0, 60), 'long_name' => $d['userLongName'] ?? '',
            'body' => $d['description'] ?? '', 'image_url' => $d['imageURL'] ?? '',
        ]);

        return response()->json(['tweetId' => $post->id], 201);
    }

    public function update(Request $r, string $app, int $id)
    {
        $d = $r->validate(['isLiked' => 'boolean', 'isDownvoted' => 'boolean', 'isRetweeted' => 'boolean', 'isFavorited' => 'boolean']);
        $post = FeedPost::where('app', $app)->where('is_active', true)->findOrFail($id);
        foreach (['isLiked' => 'like', 'isDownvoted' => 'down', 'isRetweeted' => 'repost', 'isFavorited' => 'save'] as $field => $kind) {
            if (array_key_exists($field, $d)) {
                $mark = ['feed_post_id' => $post->id, 'user_id' => $r->user()->id, 'kind' => $kind];
                $d[$field] ? FeedMark::insertOrIgnore($mark) : FeedMark::where($mark)->delete();
            }
        }

        return ['ok' => true];
    }

    /** "Hide": one's own post is deleted, somebody else's only disappears for this user. */
    public function destroy(Request $r, string $app, int $id)
    {
        $post = FeedPost::where('app', $app)->findOrFail($id);
        $post->user_id === $r->user()->id
            ? $post->delete()
            : FeedMark::insertOrIgnore(['feed_post_id' => $post->id, 'user_id' => $r->user()->id, 'kind' => 'hide']);

        return ['ok' => true];
    }
}
