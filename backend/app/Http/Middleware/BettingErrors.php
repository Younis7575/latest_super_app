<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** ApiException in lib/betting reads the text of a refusal from "error". */
class BettingErrors
{
    public function handle(Request $request, Closure $next)
    {
        $response = $next($request);
        if ($response instanceof JsonResponse && $response->getStatusCode() >= 400) {
            $data = $response->getData(true);
            $response->setData($data + ['error' => $data['message'] ?? 'Something went wrong']);
        }

        return $response;
    }
}
