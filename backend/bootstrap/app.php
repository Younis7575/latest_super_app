<?php

use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->alias(['active' => \App\Http\Middleware\Active::class, 'role' => \App\Http\Middleware\Role::class, 'plain-json' => \App\Http\Middleware\PlainJson::class]);
        // Must wrap the sign-in check, so its error gets the shape these screens expect.
        $middleware->prependToPriorityList(before: \Illuminate\Contracts\Auth\Middleware\AuthenticatesRequests::class, prepend: \App\Http\Middleware\PlainJson::class);
        $middleware->redirectGuestsTo(fn (Request $request) => match (true) {
            $request->is('api/*') => null,
            $request->is('admin*') => '/admin/login',
            default => '/login',
        });
        // Somebody already signed in who opens the sign-in page of the website.
        $middleware->redirectUsersTo('/account');
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );
        // "No query results for model [App\\Models\\...]" means nothing to an app user.
        $exceptions->render(fn (NotFoundHttpException $e, Request $request) => $request->is('api/*') && $e->getPrevious() instanceof ModelNotFoundException
            ? response()->json(['message' => 'Not found'], 404) : null);
    })->create();
