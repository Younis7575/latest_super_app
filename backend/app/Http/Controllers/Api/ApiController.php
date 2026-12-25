<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Vendor;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

abstract class ApiController extends Controller
{
    protected const PER_PAGE = 15;

    /** Signed-in user on public routes, if a token was sent. */
    protected function maybeUser(): ?User
    {
        return Auth::guard('sanctum')->user();
    }

    protected function page(Request $r): int
    {
        return max(1, (int) $r->query('page', 1));
    }

    /** The shop this manager runs. */
    protected function myVendor(Request $r): Vendor
    {
        $u = $r->user();
        abort_unless($u->role === 'manager' && $u->vendor, 403, 'Only vendors can do this');

        return $u->vendor;
    }

    protected function ok(string $message, array $data = [])
    {
        return response()->json(['message' => $message] + $data);
    }

    /** Form fields arrive as "true", "1", "on"... */
    protected function flag(mixed $v): bool
    {
        return filter_var($v, FILTER_VALIDATE_BOOL);
    }

    protected function images(Request $r, string $folder): array
    {
        return collect($r->file('photos', []))->map(fn ($f) => $f->store($folder, 'public'))->values()->all();
    }
}
