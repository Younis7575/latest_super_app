<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// Ends auctions on time even when nobody has the app open.
Schedule::call(function () {
    App\Models\HubApp::where('kind', 'auction')->get()->each(fn ($app) => app(App\Services\HubDesk::class)->closeAuctions($app));
})->everyMinute()->name('hub-auctions')->withoutOverlapping();
