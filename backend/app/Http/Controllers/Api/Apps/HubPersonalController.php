<?php

namespace App\Http\Controllers\Api\Apps;

use App\Models\HubApp;
use App\Models\HubCall;
use App\Models\HubEntry;
use App\Models\HubMessage;
use App\Models\User;
use App\Services\Firebase;
use App\Services\HubDesk;
use App\Support\Present;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/** The hub apps where people keep something of their own, talk to each other, or ask a service. */
class HubPersonalController extends HubController
{
    /** What each kind keeps. */
    private const KEEPS = ['health' => 'record', 'mood' => 'mood', 'tasks' => 'task', 'files' => 'file', 'notes' => 'note', 'planner' => 'room', 'wallet' => 'goal', 'game' => 'score', 'lingo' => 'progress', 'translate' => 'phrase', 'ai' => 'answer'];

    private function keep(string $slug, User $u): array
    {
        $app = $this->app($slug);
        abort_unless(isset(self::KEEPS[$app->kind]), 404, 'Not found');
        $this->member($app, $u);

        return [$app, $app->entries()->where('type', self::KEEPS[$app->kind])];
    }

    public function kept(string $slug, Request $r)
    {
        [$app, $q] = $this->keep($slug, $r->user());
        $rows = $q->where('user_id', $r->user()->id)->latest('updated_at')->latest('id')->limit(1000)->get();

        return ['data' => $rows->map(fn ($e) => $this->entry($e, $r->user())), 'used' => (int) $rows->sum('file_size'), 'space' => config('hub.max_storage')];
    }

    private function fields(HubApp $app, Request $r): array
    {
        $d = $r->validate([
            'title' => 'required|string|max:200', 'item_id' => 'nullable|integer', 'data' => 'nullable|array|max:20', 'ends_at' => 'nullable|date', 'status' => 'nullable|in:pending,done', 'score' => 'nullable|integer|min:0|max:100000000',
            'file' => 'nullable|file|max:10240',
        ]);
        abort_if(strlen(json_encode($d['data'] ?? [])) > 60000, 422, 'This is too long');
        abort_if(filled($d['item_id'] ?? null) && ! $app->items()->whereKey($d['item_id'])->exists(), 422, 'Not found');

        return $d;
    }

    public function keepNew(string $slug, Request $r)
    {
        $u = $r->user();
        [$app, $q] = $this->keep($slug, $u);
        $d = $this->fields($app, $r);
        abort_if($app->kind === 'ai', 400, 'Answers are saved on their own');
        abort_if($app->kind === 'files' && ! $r->hasFile('file'), 422, 'Please choose a file');
        abort_if(in_array($app->kind, ['game', 'lingo'], true) && blank($d['item_id'] ?? null), 422, 'Please choose a game or lesson');
        abort_if((clone $q)->where('user_id', $u->id)->count() >= 1000, 409, 'You have reached the limit of 1000');
        $row = ['title' => $d['title'], 'hub_item_id' => $d['item_id'] ?? null, 'data' => $d['data'] ?? [], 'ends_at' => $d['ends_at'] ?? null, 'status' => $d['status'] ?? 'pending'];
        if ($f = $r->file('file')) {
            $used = HubEntry::where('user_id', $u->id)->sum('file_size');
            abort_if($used + $f->getSize() > config('hub.max_storage'), 409, 'Your storage is full');
            // The original name is only text to show; on the disk the file has a random one.
            $row = ['file' => $f->store('hub', 'local'), 'file_size' => $f->getSize(), 'data' => ['name' => $f->getClientOriginalName(), 'mime' => $f->getMimeType()] + $row['data']] + $row;
        }
        if (in_array($app->kind, ['game', 'lingo'], true)) {
            // One row for each game or lesson; only a better result replaces it.
            $e = $app->entries()->firstOrNew(['user_id' => $u->id, 'type' => self::KEEPS[$app->kind], 'hub_item_id' => $d['item_id']], ['code' => Str::upper(Str::random(10)), 'title' => $d['title'], 'amount' => 0]);
            $e->fill(['amount' => max((float) $e->amount, $d['score'] ?? 0), 'data' => $d['data'] ?? []])->save();
        } else {
            $e = $app->entries()->create($row + ['user_id' => $u->id, 'type' => self::KEEPS[$app->kind], 'code' => Str::upper(Str::random(10))]);
        }

        return $this->ok('Saved', ['data' => $this->entry($e->refresh(), $u)]);
    }

    public function keepChange(string $slug, int $id, Request $r)
    {
        [$app, $q] = $this->keep($slug, $r->user());
        abort_if(in_array($app->kind, ['game', 'lingo'], true), 400, 'This cannot be changed');
        $e = $q->where('user_id', $r->user()->id)->findOrFail($id);
        $d = $this->fields($app, $r);
        // The file's own name and type stay.
        $e->update(['title' => $d['title'], 'data' => array_intersect_key($e->data ?? [], ['name' => 1, 'mime' => 1]) + ($d['data'] ?? $e->data ?? []), 'ends_at' => $d['ends_at'] ?? null, 'status' => $d['status'] ?? $e->status]);

        return $this->ok('Saved', ['data' => $this->entry($e, $r->user())]);
    }

    public function keepDelete(string $slug, int $id, Request $r)
    {
        [$app, $q] = $this->keep($slug, $r->user());
        DB::transaction(function () use ($app, $q, $id, $r) {
            $e = $q->where('user_id', $r->user()->id)->findOrFail($id);
            if ($app->kind === 'wallet' && $e->amount > 0) {
                $this->desk->goal($e, $e->amount, true);
            }
            $e->delete();
            if ($e->file) {
                Storage::disk('local')->delete($e->file);
            }
        });

        return $this->ok('Deleted');
    }

    public function goal(string $slug, int $id, Request $r)
    {
        [$app, $q] = $this->keep($slug, $r->user());
        abort_unless($app->kind === 'wallet', 404, 'Not found');
        $d = $r->validate(['amount' => 'required|numeric|min:0.01|max:1000000', 'out' => 'nullable']);
        $e = $this->desk->goal($q->where('user_id', $r->user()->id)->findOrFail($id), round((float) $d['amount'], 2), $this->flag($d['out'] ?? false));

        return $this->ok('Saved', ['data' => $this->entry($e, $r->user())]);
    }

    /** Ticks a lesson of a course; with all of them done the course is finished. */
    public function lesson(string $slug, int $id, Request $r)
    {
        $app = $this->app($slug);
        $n = (int) $r->validate(['lesson' => 'required|integer|min:0|max:500'])['lesson'];
        $e = $app->entries()->where(['type' => 'course', 'user_id' => $r->user()->id])->with('item')->findOrFail($id);
        $all = count(array_filter(array_map('trim', explode("\n", $e->item?->meta['lessons'] ?? ''))));
        abort_if($n >= $all, 422, 'Unknown lesson');
        $done = array_values(array_unique([...($e->data['done'] ?? []), $n]));
        $e->update(['data' => ['done' => $done] + ($e->data ?? []), 'status' => count($done) >= $all ? 'done' : 'active']);

        return $this->ok('Saved', ['data' => $this->entry($e, $r->user())]);
    }

    public function scores(string $slug, int $id)
    {
        $app = $this->app($slug);

        return ['data' => $app->entries()->where(['type' => 'score', 'hub_item_id' => $id])->with('user')->orderByDesc('amount')->orderBy('updated_at')->limit(20)->get()->map(fn ($e) => ['name' => $e->user->name, 'score' => (int) $e->amount])];
    }

    // ---- people ----

    private function face(User $u): array
    {
        return ['id' => $u->id, 'name' => $u->name, 'photo' => Present::publicUser($u)['photo'] ?? ''];
    }

    public function find(string $slug, Request $r)
    {
        $app = $this->app($slug);
        abort_unless(in_array($app->kind, ['chat', 'call', 'transfer'], true), 404, 'Not found');
        $u = HubDesk::find($r->user(), (string) $r->validate(['key' => 'required|string|max:120'])['key']);
        abort_unless($u, 404, 'No user with this email, phone or code');

        return ['data' => $this->face($u)];
    }

    private function chatApp(string $slug): HubApp
    {
        $app = $this->app($slug);
        abort_unless($app->kind === 'chat', 404, 'Not found');

        return $app;
    }

    public function chats(string $slug, Request $r)
    {
        $app = $this->chatApp($slug);
        $me = $r->user()->id;
        $last = HubMessage::where('hub_app_id', $app->id)->where(fn ($q) => $q->where('from_id', $me)->orWhere('to_id', $me))
            ->selectRaw('max(id) id, if(from_id = ?, to_id, from_id) other', [$me])->groupBy('other')->toBase()->pluck('id', 'other');
        $unread = HubMessage::where('hub_app_id', $app->id)->where('to_id', $me)->whereNull('read_at')->selectRaw('from_id, count(*) n')->groupBy('from_id')->toBase()->pluck('n', 'from_id');
        $people = User::whereIn('id', $last->keys())->get()->keyBy('id');

        return ['data' => HubMessage::whereIn('id', $last->values())->latest('id')->get()->map(function ($m) use ($me, $people, $unread) {
            $other = $m->from_id === $me ? $m->to_id : $m->from_id;

            return isset($people[$other]) ? ['user' => $this->face($people[$other]), 'text' => $m->body, 'mine' => $m->from_id === $me, 'at' => $m->created_at->format('Y-m-d H:i:s'), 'unread' => (int) ($unread[$other] ?? 0)] : null;
        })->filter()->values()];
    }

    public function chat(string $slug, int $id, Request $r)
    {
        $app = $this->chatApp($slug);
        $me = $r->user()->id;
        $after = (int) ($r->validate(['after' => 'nullable|integer'])['after'] ?? 0);
        $q = HubMessage::where('hub_app_id', $app->id)->where(fn ($q) => $q->where(['from_id' => $me, 'to_id' => $id])->orWhere(fn ($w) => $w->where(['from_id' => $id, 'to_id' => $me])));
        $rows = $q->where('id', '>', $after)->latest('id')->limit(200)->get()->reverse()->values();
        HubMessage::where(['hub_app_id' => $app->id, 'from_id' => $id, 'to_id' => $me])->whereNull('read_at')->update(['read_at' => now()]);

        return ['data' => $rows->map(fn ($m) => $this->message($m, $me)), 'read_to' => (int) HubMessage::where(['hub_app_id' => $app->id, 'from_id' => $me, 'to_id' => $id])->whereNotNull('read_at')->max('id')];
    }

    private function message(HubMessage $m, int $me): array
    {
        return ['id' => $m->id, 'text' => $m->body, 'mine' => $m->from_id === $me, 'at' => $m->created_at->format('Y-m-d H:i:s')];
    }

    public function say(string $slug, int $id, Request $r, Firebase $firebase)
    {
        $app = $this->chatApp($slug);
        $u = $r->user();
        $this->member($app, $u);
        $text = $r->validate(['text' => 'required|string|max:4000'])['text'];
        $to = User::where('is_active', true)->where('role', '!=', 'admin')->whereKeyNot($u->id)->findOrFail($id);
        $m = HubMessage::create(['hub_app_id' => $app->id, 'from_id' => $u->id, 'to_id' => $to->id, 'body' => $text]);
        $firebase->notifyTopic((string) $to->id, $u->name, Str::limit($text, 80));

        return $this->ok('Sent', ['data' => $this->message($m, $u->id)]);
    }

    // ---- calls ----

    private function callApp(string $slug): HubApp
    {
        $app = $this->app($slug);
        abort_unless($app->kind === 'call', 404, 'Not found');
        // Nobody picked up, or a phone was switched off in the middle.
        HubCall::where('status', 'ringing')->where('created_at', '<', now()->subSeconds(45))->update(['status' => 'missed', 'ended_at' => now()]);
        HubCall::where('status', 'active')->where('updated_at', '<', now()->subHours(6))->update(['status' => 'ended', 'ended_at' => now()]);

        return $app;
    }

    private function callOut(HubCall $c, User $u): array
    {
        $out = $c->caller_id === $u->id;

        return ['id' => $c->id, 'status' => $c->status, 'video' => $c->video, 'outgoing' => $out, 'person' => $this->face($out ? $c->callee : $c->caller), 'at' => $c->created_at->format('d M, H:i'),
            'seconds' => $c->answered_at && $c->ended_at ? (int) $c->answered_at->diffInSeconds($c->ended_at) : 0];
    }

    private function myCall(int $id, User $u): HubCall
    {
        return HubCall::where(fn ($q) => $q->where('caller_id', $u->id)->orWhere('callee_id', $u->id))->findOrFail($id);
    }

    public function calls(string $slug, Request $r)
    {
        $this->callApp($slug);
        $u = $r->user();
        $in = HubCall::where(['callee_id' => $u->id, 'status' => 'ringing'])->latest('id')->first();

        return ['incoming' => $in ? $this->callOut($in, $u) + ['offer' => $in->offer] : null,
            'data' => HubCall::with('caller', 'callee')->where(fn ($q) => $q->where('caller_id', $u->id)->orWhere('callee_id', $u->id))->latest('id')->limit(50)->get()->map(fn ($c) => $this->callOut($c, $u))];
    }

    public function call(string $slug, Request $r, Firebase $firebase)
    {
        $app = $this->callApp($slug);
        $u = $r->user();
        $this->member($app, $u);
        $d = $r->validate(['user_id' => 'required|integer', 'video' => 'nullable', 'offer' => 'required|string|max:200000']);
        $to = User::where('is_active', true)->where('role', '!=', 'admin')->whereKeyNot($u->id)->findOrFail($d['user_id']);
        abort_if(HubCall::whereIn('status', ['ringing', 'active'])->where(fn ($q) => $q->where('caller_id', $to->id)->orWhere('callee_id', $to->id))->exists(), 409, 'This person is in another call');
        $c = HubCall::create(['caller_id' => $u->id, 'callee_id' => $to->id, 'video' => $this->flag($d['video'] ?? true), 'offer' => $d['offer'], 'status' => 'ringing']);
        $firebase->notifyTopic((string) $to->id, $app->vendorType->name, "{$u->name} is calling you");

        return $this->ok('Calling', ['data' => $this->callOut($c, $u)]);
    }

    public function callState(string $slug, int $id, Request $r)
    {
        $this->callApp($slug);
        $c = $this->myCall($id, $r->user());

        return ['data' => $this->callOut($c, $r->user()) + ['answer' => $c->caller_id === $r->user()->id ? $c->answer : null]];
    }

    public function callAnswer(string $slug, int $id, Request $r)
    {
        $this->callApp($slug);
        $answer = $r->validate(['answer' => 'required|string|max:200000'])['answer'];
        $done = HubCall::where(['id' => $id, 'callee_id' => $r->user()->id, 'status' => 'ringing'])->update(['answer' => $answer, 'status' => 'active', 'answered_at' => now()]);
        abort_unless($done, 409, 'This call is over');

        return $this->ok('Connected');
    }

    public function callEnd(string $slug, int $id, Request $r)
    {
        $this->callApp($slug);
        $c = $this->myCall($id, $r->user());
        if (in_array($c->status, ['ringing', 'active'], true)) {
            $c->update(['status' => $c->status === 'active' ? 'ended' : ($c->caller_id === $r->user()->id ? 'missed' : 'declined'), 'ended_at' => now()]);
        }

        return $this->ok('Ended');
    }

    // ---- services outside ----

    private function gemini(string $prompt): string
    {
        $g = config('services.gemini');
        abort_unless($g['key'], 503, 'The AI is not set up yet. Please contact support.');
        try {
            $parts = Http::withHeaders(['x-goog-api-key' => $g['key']])->timeout(45)
                ->post("https://generativelanguage.googleapis.com/v1beta/models/{$g['model']}:generateContent", ['contents' => [['role' => 'user', 'parts' => [['text' => $prompt]]]]])
                ->throw()->json('candidates.0.content.parts', []);
        } catch (\Throwable $e) {
            report($e);
            abort(502, 'The AI could not answer. Please try again later.');
        }

        return trim(implode('', array_column($parts, 'text'))) ?: 'I have no answer to that.';
    }

    public function ai(string $slug, int $id, Request $r)
    {
        [$app] = $this->keep($slug, $r->user());
        abort_unless($app->kind === 'ai', 404, 'Not found');
        $text = $r->validate(['text' => 'required|string|max:6000'])['text'];
        $tool = $app->items()->where('is_active', true)->findOrFail($id);
        $answer = $this->gemini(trim($tool->meta['prompt'] ?? $tool->title)."\n\n".$text);
        $e = $app->entries()->create(['user_id' => $r->user()->id, 'hub_item_id' => $id, 'type' => 'answer', 'code' => Str::upper(Str::random(10)), 'title' => $tool->title, 'status' => 'done', 'data' => ['ask' => Str::limit($text, 2000), 'text' => $answer]]);

        return $this->ok('Done', ['data' => $this->entry($e->refresh(), $r->user())]);
    }

    public function translate(string $slug, Request $r)
    {
        [$app] = $this->keep($slug, $r->user());
        abort_unless($app->kind === 'translate', 404, 'Not found');
        $d = $r->validate(['text' => 'required|string|max:450', 'from' => 'required|string|regex:/^[a-z]{2}$/', 'to' => 'required|string|regex:/^[a-z]{2}$/|different:from']);
        $key = 'tr:'.md5($d['from'].$d['to'].$d['text']);
        if (! $text = Cache::get($key)) {
            try {
                // Only the text and the two languages leave the server, nothing about the user.
                $a = Http::connectTimeout(5)->timeout(12)->retry(3, 200)->get(config('hub.mymemory'), ['q' => $d['text'], 'langpair' => "{$d['from']}|{$d['to']}"])->throw()->json();
            } catch (\Throwable $e) {
                report($e);
                abort(502, 'The translator could not be reached. Please try again later.');
            }
            abort_unless((int) ($a['responseStatus'] ?? 0) === 200 && filled($a['responseData']['translatedText'] ?? null), 429, 'The free translator has reached its limit for today.');
            Cache::put($key, $text = html_entity_decode($a['responseData']['translatedText'], ENT_QUOTES), now()->addDays(30));
        }

        return ['text' => $text];
    }
}
