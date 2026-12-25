<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * For the screens that use ApiMethod in the app: they send JSON without saying so,
 * and expect errors as {"message": {"error": ["..."]}}.
 */
class PlainJson
{
    public function handle(Request $request, Closure $next)
    {
        if (! $request->isJson() && is_array($body = json_decode($request->getContent(), true))) {
            $request->merge($body);
        }
        $response = $next($request);
        if ($response instanceof JsonResponse && $response->getStatusCode() >= 400) {
            $message = $response->getData(true)['message'] ?? 'Something went wrong';
            $response->setData(['message' => ['error' => [is_string($message) ? $message : 'Something went wrong']]]);
        }

        return $response;
    }
}
