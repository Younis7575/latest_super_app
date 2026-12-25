<?php

namespace Tests\Feature\Apps;

use App\Models\MusicSection;
use App\Models\MusicSong;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class MusicTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        MusicSection::query()->delete();
        MusicSong::query()->delete(); // demo rows, when other tests have seeded them
    }

    public function test_sections_songs_sound_and_play_count(): void
    {
        Storage::fake('public')->put('music/a.m4a', '0123456789');
        [$a, $b] = [MusicSong::create(['title' => 'A', 'artist' => 'X', 'audio' => 'music/a.m4a']), MusicSong::create(['title' => 'B', 'artist' => 'X', 'audio' => 'gone.m4a', 'is_active' => false])];
        $s = MusicSection::create(['title' => 'New']);
        MusicSection::create(['title' => 'Empty']);
        $s->songs()->sync([$a->id, $b->id]);
        $this->postJson('/api/music/get_music_section', ['page_no' => 1])->assertOk()->assertJsonCount(1, 'result')->assertJsonCount(1, 'result.0.data')
            ->assertJsonPath('status', 200)->assertJsonPath('result.0.data.0.artist_name', 'X')->assertJsonPath('more_page', false);
        $url = $this->postJson('/api/music/get_music_section_detail', ['section_id' => (string) $s->id, 'page_no' => 1])->assertOk()->assertJsonCount(1, 'result')->json('result.0.music');
        $this->get($url, ['Range' => 'bytes=0-1'])->assertStatus(206)->assertHeader('Content-Range', 'bytes 0-1/10');
        $this->get("/api/music/songs/{$b->id}/audio")->assertNotFound();
        $this->postJson('/api/music/add_content_play', ['content_id' => (string) $a->id])->assertOk();
        $this->assertSame(1, $a->fresh()->plays);
    }
}
