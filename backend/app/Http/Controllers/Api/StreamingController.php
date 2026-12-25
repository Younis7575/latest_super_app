<?php

namespace App\Http\Controllers\Api;

use App\Models\Category;
use App\Models\StreamEpisode;
use App\Models\StreamSeason;
use App\Models\StreamTitle;
use Illuminate\Http\Request;

/** Movies and series. The app puts "storage/" in front of every picture name. */
class StreamingController extends ApiController
{
    public function home()
    {
        return ['status' => true, 'message' => 'OK',
            'featured' => $this->titles()->where('is_featured', true)->limit(10)->get()->map($this->present(...)),
            'topPickup' => $this->titles()->where('top_pickup', true)->limit(15)->get()->map($this->present(...)),
            'category' => $this->categoryQuery()->limit(15)->get()->map($this->category(...)),
        ];
    }

    public function categories(Request $r)
    {
        return $this->list($this->part($this->categoryQuery(), $r)->get()->map($this->category(...)));
    }

    public function byCategory(Request $r)
    {
        $id = (int) $r->input('category_id');

        return $this->list($this->part($this->titles()->whereHas('categories', fn ($q) => $q->whereKey($id)), $r)->get()->map($this->present(...)));
    }

    public function moreLike(Request $r)
    {
        $title = StreamTitle::with('categories')->findOrFail((int) $r->input('content_id'));
        $q = $this->titles()->whereKeyNot($title->id)->whereHas('categories', fn ($q) => $q->whereKey($title->categories->modelKeys()));

        return $this->list($this->part($q, $r)->get()->map($this->present(...)));
    }

    public function search(Request $r)
    {
        $q = $this->titles()
            ->when($r->input('keyword'), fn ($q, $k) => $q->whereLike('title', '%'.addcslashes((string) $k, '%_\\').'%'))
            ->when((int) $r->input('content_type'), fn ($q, $t) => $q->where('content_type', $t))
            ->when((int) $r->input('category_id'), fn ($q, $c) => $q->whereHas('categories', fn ($x) => $x->whereKey($c)));

        return $this->list($this->part($q, $r)->get()->map($this->present(...)));
    }

    public function show(Request $r)
    {
        return ['status' => true, 'message' => 'OK', 'data' => $this->present($this->titles()->findOrFail((int) $r->input('content_id')))];
    }

    /** For a series the app sends the id of the episode. */
    public function view(Request $r)
    {
        ($r->input('content_type') == 1 ? StreamTitle::query() : StreamEpisode::query())->whereKey((int) $r->input('content_id'))->increment('views_count');

        return ['status' => true, 'message' => 'OK'];
    }

    public function saved(Request $r)
    {
        $me = $r->user()->id;

        return $this->list($this->part($this->titles()->whereHas('savedBy', fn ($q) => $q->whereKey($me)), $r)->get()->map($this->present(...)));
    }

    public function toggleSaved(Request $r)
    {
        $title = StreamTitle::where('is_active', true)->findOrFail((int) $r->input('item_id'));
        $title->savedBy()->toggle([$r->user()->id]);

        return ['status' => true, 'message' => 'Saved list updated'];
    }

    private function titles()
    {
        return StreamTitle::where('is_active', true)->with(['categories', 'seasons.episodes'])->latest('id');
    }

    private function categoryQuery()
    {
        return Category::where('is_active', true)->whereHas('vendorType', fn ($q) => $q->where('slug', 'streaming'))->withCount(['streamTitles' => fn ($q) => $q->where('is_active', true)])->orderBy('sort')->orderBy('id');
    }

    private function part($q, Request $r)
    {
        return $q->offset(max(0, (int) $r->input('start')))->limit(min(50, max(1, (int) $r->input('limit', 15))));
    }

    private function list($data): array
    {
        return ['status' => true, 'message' => 'OK', 'data' => $data->values()];
    }

    private function category(Category $c): array
    {
        return ['id' => $c->id, 'title' => $c->name, 'image' => (string) $c->photo, 'description' => '', 'total_content_count' => (int) $c->stream_titles_count] + $this->dates($c);
    }

    private function present(StreamTitle $t): array
    {
        return [
            'id' => $t->id, 'content_type' => $t->content_type, 'title' => $t->title, 'description' => (string) $t->description, 'duration' => $t->duration,
            'category_ids' => $t->categories->modelKeys() ? implode(',', $t->categories->modelKeys()) : '', 'poster' => (string) $t->poster,
            'is_featured' => (int) $t->is_featured, 'is_premium' => 0, 'top_pickup' => (int) $t->top_pickup, 'is_active' => 1,
            'categories' => $t->categories->map($this->category(...)),
            // The player reads seasons[0] whenever this is a list, so a film must not send an empty one.
            'seasons' => $t->content_type === 1 || $t->seasons->isEmpty() ? null : $t->seasons->map(fn (StreamSeason $s) => [
                'id' => $s->id, 'content_id' => $t->id, 'title' => $s->title,
                'episodes' => $s->episodes->map(fn ($e) => [
                    'id' => $e->id, 'season_id' => $s->id, 'episode_number' => $e->episode_number, 'title' => $e->title,
                    'description' => (string) $e->description, 'duration' => $e->duration, 'episode_thumbnail' => (string) ($e->episode_thumbnail ?: $t->poster),
                ] + $this->video($e) + $this->dates($e)),
            ] + $this->dates($s)),
        ] + $this->video($t) + $this->dates($t);
    }

    private function video($x): array
    {
        return ['source_type' => $x->source_type, 'source_url' => (string) $x->source_url, 'views_count' => $x->views_count];
    }

    private function dates($x): array
    {
        return ['created_at' => $x->created_at?->toISOString() ?? '', 'updated_at' => $x->updated_at?->toISOString() ?? ''];
    }
}
