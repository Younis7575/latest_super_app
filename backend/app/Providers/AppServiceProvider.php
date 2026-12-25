<?php

namespace App\Providers;

use App\Services\Firebase;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->singleton(Firebase::class);
    }

    public function boot(): void
    {
        Model::preventSilentlyDiscardingAttributes(! app()->isProduction());
        RateLimiter::for('auth', fn (Request $r) => Limit::perMinute(app()->isLocal() ? 120 : 20)->by($r->ip()));
        RateLimiter::for('otp', fn (Request $r) => [Limit::perMinute(3)->by('otp'.$r->input('phone')), Limit::perHour(20)->by('otp-ip'.$r->ip())]);
    }
}
