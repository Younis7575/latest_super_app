<?php

namespace App\Support;

use App\Models\Setting;

/** Small helpers for the pages of the public website. */
class Site
{
    public static function name(): string
    {
        return (string) Setting::get('app_name', 'Super App');
    }

    /** Address of a file in public/site that changes when the file does. */
    public static function asset(string $file): string
    {
        return asset("site/{$file}").'?v='.@filemtime(public_path("site/{$file}"));
    }
}
