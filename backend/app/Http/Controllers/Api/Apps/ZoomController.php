<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

/** Creates meetings with the company's Zoom account. The keys stay on the server (ZOOM_* in .env). */
class ZoomController extends Controller
{
    public function store(Request $r)
    {
        $d = $r->validate(['topic' => 'required|string|max:200', 'start_time' => 'required|date|after:-1 day']);
        $z = config('services.zoom');
        if (! $z['account_id'] || ! $z['client_id'] || ! $z['client_secret']) {
            return response()->json(['message' => 'Zoom is not set up yet. Please contact support.'], 503);
        }
        try {
            $token = Cache::remember('zoom-token', 3000, fn () => Http::asForm()->timeout(15)->withBasicAuth($z['client_id'], $z['client_secret'])
                ->post('https://zoom.us/oauth/token', ['grant_type' => 'account_credentials', 'account_id' => $z['account_id']])->throw()->json('access_token'));
            $meeting = Http::withToken($token)->timeout(15)->post('https://api.zoom.us/v2/users/me/meetings', [
                'topic' => $d['topic'], 'type' => 2, 'start_time' => now()->parse($d['start_time'])->utc()->format('Y-m-d\TH:i:s\Z'), 'duration' => 60, 'timezone' => 'UTC',
                'settings' => ['join_before_host' => true, 'participant_video' => true, 'host_video' => true],
            ])->throw()->json();
        } catch (\Throwable $e) {
            report($e);
            Cache::forget('zoom-token');

            return response()->json(['message' => 'Zoom did not accept the meeting. Please try again later.'], 502);
        }

        // The app reads the number as text. No start_url: with it anybody could act as the host's account.
        return response()->json(['id' => (string) $meeting['id'], 'topic' => $meeting['topic'], 'start_time' => $meeting['start_time'], 'join_url' => $meeting['join_url'], 'start_url' => ''], 201);
    }
}
