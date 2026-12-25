<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

/** Turning an account off in the admin panel stops it at once, not only at the next login. */
class Active
{
    public function handle(Request $request, Closure $next)
    {
        abort_unless($request->user()?->is_active, 401, 'Your account has been turned off');

        return $next($request);
    }
}
