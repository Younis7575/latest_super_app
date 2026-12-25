<?php

namespace App\Http\Controllers\Api;

use App\Models\ChatMessage;
use App\Models\DriverLocation;
use App\Models\Order;
use App\Models\User;
use App\Services\Dispatch;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

/** What the app asks for every few seconds: order status, the driver's position, new orders for a driver, and chat. */
class LiveController extends ApiController
{
    private const CHANNELS = ['customerVendor', 'customerDriver', 'driverVendor'];

    public function order(string $code, Request $r)
    {
        $o = Order::where('code', $code)->first();
        abort_unless($o && $this->side($o, $r->user()), 404, 'Order not found');

        return ['data' => ['status' => $o->status, 'driver_id' => $o->driver_id]];
    }

    /** Only customers whose order this driver is doing now may follow the driver. */
    public function driver(int $id, Request $r)
    {
        $u = $r->user();
        $may = $u->id === $id || Order::where('driver_id', $id)->where('user_id', $u->id)->whereNotIn('status', Order::FINAL)->exists();
        $at = $may ? DriverLocation::find($id) : null;

        return ['data' => $at?->only(['lat', 'long', 'rotation'])];
    }

    public function me(Request $r, Dispatch $dispatch)
    {
        $u = $r->user();

        return ['data' => [
            'online' => (int) $u->is_online,
            'free' => $u->assignedOrders()->exists() ? 0 : 1,
            'new_order' => $u->is_online ? $dispatch->offerFor($u) : null,
        ]];
    }

    public function location(Request $r)
    {
        $d = $r->validate(['lat' => 'required|numeric|between:-90,90', 'long' => 'required|numeric|between:-180,180', 'rotation' => 'nullable|numeric']);
        DriverLocation::updateOrCreate(['user_id' => $r->user()->id], ['rotation' => $d['rotation'] ?? 0] + $d)->touch();

        return $this->ok('Location saved');
    }

    public function messages(Request $r)
    {
        $d = $r->validate(['path' => 'required|string|max:200', 'after' => 'nullable|integer']);
        [$order, $channel] = $this->room($d['path'], $r->user());
        $rows = ChatMessage::where(['order_id' => $order->id, 'channel' => $channel])->where('id', '>', $d['after'] ?? 0)->orderBy('id')->limit(500)->get();

        return ['data' => $rows->map(fn ($m) => $this->present($m))];
    }

    public function send(Request $r)
    {
        $d = $r->validate(['path' => 'required|string|max:200', 'text' => 'required_without:photo|nullable|string|max:2000', 'photo' => 'nullable|image|max:8192']);
        [$order, $channel, $sender] = $this->room($d['path'], $r->user());
        $m = ChatMessage::create([
            'order_id' => $order->id, 'channel' => $channel, 'user_id' => $r->user()->id, 'sender' => $sender,
            'text' => $d['text'] ?? '', 'photo' => $r->hasFile('photo') ? $r->file('photo')->store('chat', 'public') : null,
        ]);

        return $this->ok('Message saved', ['data' => $this->present($m)]);
    }

    private function present(ChatMessage $m): array
    {
        return [
            'id' => $m->id, 'text' => (string) $m->text, 'userId' => $m->sender, 'timestamp' => $m->created_at->getTimestampMs(),
            'photos' => $m->photo ? [['url' => Storage::disk('public')->url($m->photo), 'fileName' => basename($m->photo)]] : [],
        ];
    }

    /** The app names a chat orders/{code}/{channel}/chats. Returns the order, the channel and the name the app uses for the sender. */
    private function room(string $path, User $u): array
    {
        $p = explode('/', $path);
        $channel = $p[2] ?? '';
        $order = Order::where('code', $p[1] ?? '')->first();
        $side = $order ? $this->side($order, $u) : null;
        abort_unless($side && in_array($channel, self::CHANNELS, true) && stripos($channel, $side) !== false, 403, 'You can not open this chat');

        return [$order, $channel, $side === 'vendor' ? "vendor_{$order->vendor_id}" : (string) $u->id];
    }

    private function side(Order $o, User $u): ?string
    {
        return match (true) {
            $o->user_id === $u->id => 'customer',
            $o->driver_id === $u->id => 'driver',
            $u->role === 'manager' && $o->vendor_id && $u->vendor_id === $o->vendor_id => 'vendor',
            default => null,
        };
    }
}
