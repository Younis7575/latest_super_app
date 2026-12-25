<?php

namespace App\Http\Controllers\Api;

use App\Models\SocialPost;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

/** Connectify (posts, reels, stories) and Hot or Not. The writer is always the signed-in user, never the user_id in the body. */
class SocialController extends ApiController
{
    public const POST = 1;

    public const REEL = 2;

    public const STORY = 3;

    public function feed()
    {
        return ['data' => $this->visible()->whereIn('type', [self::POST, self::REEL])->limit(100)->get()->map($this->present(...))];
    }

    public function posts(int $user)
    {
        return ['data' => $this->visible()->where('type', self::POST)->where('user_id', $user)->limit(100)->get()->map($this->present(...))];
    }

    public function reels(int $user)
    {
        return ['data' => $this->visible()->where('type', self::REEL)->where('user_id', $user)->paginate(50)->through($this->present(...))];
    }

    public function stories(int $user)
    {
        return ['data' => $this->visible()->where('type', self::STORY)->where('user_id', $user)->where('created_at', '>', now()->subDay())->limit(100)->get()->map($this->present(...))];
    }

    public function store(Request $r, int $type)
    {
        $d = $r->validate(['title' => 'nullable|string|max:255', 'image' => 'required|image|max:10240']);
        $post = $r->user()->socialPosts()->create(['type' => $type, 'title' => $d['title'] ?? '', 'image' => $d['image']->store('social', 'public')]);

        return $this->ok('Posted', ['data' => $this->written($post)]);
    }

    public function update(Request $r, int $id)
    {
        $d = $r->validate(['title' => 'nullable|string|max:255', 'image' => 'nullable|image|max:10240']);
        $post = $r->user()->socialPosts()->findOrFail($id);
        $old = null;
        if (isset($d['image'])) {
            $old = $post->image;
            $post->image = $d['image']->store('social', 'public');
        }
        $post->title = $d['title'] ?? $post->title;
        $post->save();
        if ($old && str_starts_with($old, 'social/')) {
            Storage::disk('public')->delete($old);
        }

        // The app's PUT helper waits for 202.
        return response()->json(['message' => 'Updated', 'data' => $this->written($post)], $r->isMethod('put') ? 202 : 200);
    }

    public function like(Request $r)
    {
        $post = $this->target($r);
        $post->likes()->firstOrCreate(['user_id' => $r->user()->id]);

        return $this->ok('Liked', ['data' => $this->present($this->reload($post))]);
    }

    public function unlike(Request $r)
    {
        $post = $this->target($r);
        $post->likes()->where('user_id', $r->user()->id)->delete();

        return $this->ok('Like removed', ['data' => $this->present($this->reload($post))]);
    }

    public function vote(Request $r, bool $hot)
    {
        $post = $this->target($r);
        $post->votes()->updateOrCreate(['user_id' => $r->user()->id], ['hot' => $hot]);

        return $this->ok('Vote saved');
    }

    public function comments(int $id)
    {
        $list = SocialPost::where('is_active', true)->findOrFail($id)->comments()->latest('id')->limit(200)->get();

        return $this->ok('Comments', ['data' => $list->map(fn ($c) => [
            'id' => $c->id, 'post_id' => $c->social_post_id, 'level' => 0, 'parent_id' => 0, 'user_id' => $c->user_id, 'type' => 1,
            'comment' => $c->comment, 'filename' => null, 'status' => 1, 'created_at' => $c->created_at->toISOString(), 'updated_at' => $c->updated_at->toISOString(), 'deleted_at' => null,
        ])]);
    }

    public function comment(Request $r)
    {
        $d = $r->validate(['comment' => 'required|string|max:1000']);
        $c = $this->target($r)->comments()->create(['user_id' => $r->user()->id, 'comment' => $d['comment']]);

        return $this->ok('Comment added', ['data' => [
            'id' => $c->id, 'user_id' => (string) $c->user_id, 'post_id' => (string) $c->social_post_id, 'comment' => $c->comment, 'status' => 1,
            'created_at' => $c->created_at->toISOString(), 'updated_at' => $c->updated_at->toISOString(),
        ]]);
    }

    private function target(Request $r): SocialPost
    {
        return SocialPost::where('is_active', true)->findOrFail($r->validate(['post_id' => 'required|integer'])['post_id']);
    }

    private function visible()
    {
        $me = $this->maybeUser()?->id ?? 0;

        return SocialPost::where('is_active', true)->withCount(['likes', 'comments'])->with(['votes' => fn ($q) => $q->where('user_id', $me)])->latest('id');
    }

    private function reload(SocialPost $p): SocialPost
    {
        return $this->visible()->findOrFail($p->id);
    }

    private function present(SocialPost $p): array
    {
        $vote = $p->votes->first();

        return [
            'id' => $p->id, 'user_id' => $p->user_id, 'type' => $p->type, 'title' => $p->title,
            // The app puts its own folder in front of this name; see the assets/uploads route.
            'image' => basename($p->image),
            'total_view' => (int) $p->total_view, 'total_like' => (int) $p->likes_count, 'total_comment' => (int) $p->comments_count, 'total_share' => (int) $p->total_share,
            'status' => '1', 'hot_unhot' => $vote ? (int) $vote->hot : null,
            'created_at' => $p->created_at->toISOString(), 'created_by' => $p->user_id, 'updated_at' => $p->updated_at->toISOString(), 'updated_by' => null,
        ];
    }

    /** Models for a saved post hold user_id as text. */
    private function written(SocialPost $p): array
    {
        return ['user_id' => (string) $p->user_id] + $this->present($this->reload($p));
    }
}
