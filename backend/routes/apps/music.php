<?php

use App\Http\Controllers\Api\Apps\MusicController;
use Illuminate\Support\Facades\Route;

Route::prefix('music')->group(function () {
    Route::post('get_music_section', [MusicController::class, 'sections']);
    Route::post('get_music_section_detail', [MusicController::class, 'section']);
    Route::post('get_episode_audio_by_content', [MusicController::class, 'episodes']);
    Route::post('add_content_play', [MusicController::class, 'played'])->middleware('throttle:30,1');
    Route::get('songs/{song}/audio', [MusicController::class, 'audio'])->name('music.audio');
});
