<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Controller;
use App\Models\MusicSection;
use App\Models\MusicSong;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

/** Music mini app: answers in the shape the app already reads (status, result, page fields). */
class MusicController extends Controller
{
    public function sections(Request $r)
    {
        $page = MusicSection::where('is_active', true)->whereHas('songs', fn ($q) => $q->where('is_active', true))
            ->with(['songs' => fn ($q) => $q->where('is_active', true)->orderBy('music_songs.id')])
            ->orderBy('sort')->orderBy('id')->paginate(20, ['*'], 'page_no', max(1, (int) $r->input('page_no', 1)));

        return $this->page($page, fn (MusicSection $s) => [
            'id' => $s->id, 'content_type' => 1, 'title' => $s->title, 'short_title' => $s->short_title ?? '', 'screen_layout' => $s->layout,
            'view_all' => 1, 'status' => 1, 'data' => $s->songs->take(12)->map(fn ($m) => $this->song($m))->values(),
        ]);
    }

    public function section(Request $r)
    {
        $s = MusicSection::where('is_active', true)->findOrFail((int) $r->input('section_id'));

        return $this->page($s->songs()->where('is_active', true)->orderBy('music_songs.id')->paginate(20, ['*'], 'page_no', max(1, (int) $r->input('page_no', 1))), fn ($m) => $this->song($m));
    }

    /** The player asks for the episodes of what is playing; a song has none. */
    public function episodes()
    {
        return ['status' => 200, 'message' => '', 'result' => [], 'total_rows' => 0, 'total_page' => 0, 'current_page' => 1, 'more_page' => false];
    }

    public function played(Request $r)
    {
        MusicSong::whereKey((int) $r->input('content_id'))->increment('plays');

        return ['status' => 200, 'message' => 'OK'];
    }

    /** Phones ask for a song piece by piece, which this answer supports on every web server. */
    public function audio(MusicSong $song)
    {
        abort_unless($song->is_active && Storage::disk('public')->exists($song->audio), 404);

        return response()->file(Storage::disk('public')->path($song->audio));
    }

    private function page($page, callable $map): array
    {
        return ['status' => 200, 'message' => '', 'result' => collect($page->items())->map($map)->values(), 'total_rows' => $page->total(),
            'total_page' => $page->lastPage(), 'current_page' => $page->currentPage(), 'more_page' => $page->hasMorePages()];
    }

    private function song(MusicSong $s): array
    {
        $image = $s->image ? asset('storage/'.$s->image) : '';

        return ['id' => $s->id, 'content_type' => 1, 'title' => $s->title, 'name' => $s->title, 'portrait_img' => $image, 'landscape_img' => $image, 'image' => $image,
            'description' => $s->description ?: $s->artist, 'artist_name' => $s->artist, 'music_upload_type' => 'server_video', 'music' => route('music.audio', $s),
            'total_played' => $s->plays, 'is_buy' => 1, 'status' => 1];
    }
}
