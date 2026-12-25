<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

/** The chatbot answers with Google's Gemini. The key stays on the server (GEMINI_* in .env). */
class ChatbotController extends Controller
{
    public function store(Request $r)
    {
        $d = $r->validate([
            'messages' => 'required|array|min:1|max:20', 'messages.*.role' => 'required|in:user,model', 'messages.*.text' => 'required|string|max:8000',
        ]);
        $g = config('services.gemini');
        if (! $g['key']) {
            return response()->json(['message' => 'The chatbot is not set up yet. Please contact support.'], 503);
        }
        try {
            $answer = Http::withHeaders(['x-goog-api-key' => $g['key']])->timeout(45)
                ->post("https://generativelanguage.googleapis.com/v1beta/models/{$g['model']}:generateContent", [
                    'contents' => array_map(fn ($m) => ['role' => $m['role'], 'parts' => [['text' => $m['text']]]], $d['messages']),
                ])->throw()->json('candidates.0.content.parts', []);
        } catch (\Throwable $e) {
            report($e);

            return response()->json(['message' => 'The chatbot could not answer. Please try again later.'], 502);
        }

        return ['text' => trim(implode('', array_column($answer, 'text'))) ?: 'I have no answer to that.'];
    }
}
