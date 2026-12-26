<?php

namespace App\Support;

use App\Models\Setting;
use App\Models\User;
use Illuminate\Support\Facades\Auth;

/** Small helpers for the pages of the public website. */
class Site
{
    /** Apps whose shops, menus and services can be ordered in the browser. */
    public const ORDER_HERE = ['commerce', 'food', 'grocery', 'pharmacy', 'booking', 'service'];

    public const STATUS = [
        'scheduled' => 'Planned', 'pending' => 'Waiting for the shop', 'preparing' => 'Being prepared', 'ready' => 'Ready',
        'enroute' => 'On the way', 'delivered' => 'Completed', 'cancelled' => 'Cancelled', 'failed' => 'Not completed',
    ];

    public static function name(): string
    {
        return (string) Setting::get('app_name', 'Super App');
    }

    public static function money(float|int|null $amount): string
    {
        return ($amount < 0 ? '-' : '').Setting::get('currency', '$').number_format(abs((float) $amount), 2);
    }

    public static function customer(): ?User
    {
        return Auth::guard('site')->user();
    }

    public static function photo(mixed $photos): string
    {
        $first = is_array($photos) ? ($photos[0] ?? null) : $photos;

        return Present::image(is_string($first) ? $first : null);
    }

    /** Things in the basket, for the number in the header. */
    public static function cartCount(): int
    {
        return (int) collect(session('cart', []))->flatten(1)->sum('selected_qty');
    }

    /** Address of a file in public/site that changes when the file does. */
    public static function asset(string $file): string
    {
        return asset("site/{$file}").'?v='.@filemtime(public_path("site/{$file}"));
    }

    /** What a person typed, safe inside a LIKE. */
    public static function like(string $text): string
    {
        return '%'.addcslashes($text, '%_\\').'%';
    }
}
