<?php

namespace Tests\Feature\Apps;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class ChatbotTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    public function test_it_needs_a_login_and_a_key_and_then_answers(): void
    {
        $ask = ['messages' => [['role' => 'user', 'text' => 'Hi']]];
        $this->postJson('/api/chatbot', $ask)->assertUnauthorized();
        $this->actingAs(User::create(['name' => 'A', 'email' => 'a@chat.test', 'password' => 'password', 'role' => 'client'])->fresh(), 'sanctum');
        config(['services.gemini' => ['key' => '', 'model' => 'm']]);
        $this->postJson('/api/chatbot', $ask)->assertStatus(503);
        config(['services.gemini' => ['key' => 'secret', 'model' => 'm']]);
        Http::fakeSequence()->push(['candidates' => [['content' => ['parts' => [['text' => 'Hel'], ['text' => 'lo']]]]]])->push([], 500);
        $this->postJson('/api/chatbot', $ask)->assertOk()->assertExactJson(['text' => 'Hello']);
        $this->postJson('/api/chatbot', $ask)->assertStatus(502)->assertDontSee('secret');
        $this->postJson('/api/chatbot', ['messages' => []])->assertUnprocessable();
    }
}
