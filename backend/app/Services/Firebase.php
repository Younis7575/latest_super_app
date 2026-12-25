<?php

namespace App\Services;

use App\Models\Setting;
use Firebase\JWT\JWK;
use Firebase\JWT\JWT;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Push messages (FCM), and the check of Google and Apple sign-in tokens. Accounts, orders, chat and
 * positions live in this application's own database.
 * Push works once storage/app/private/firebase.json (a service account key) is present; until then it does nothing.
 */
class Firebase
{
    private const GOOGLE_JWKS = 'https://www.googleapis.com/oauth2/v3/certs';

    private const APPLE_JWKS = 'https://appleid.apple.com/auth/keys';

    private const APPLE_APP = 'com.superapp.creativeitpark';

    private ?array $account = null;

    public function __construct()
    {
        $file = storage_path('app/private/firebase.json');
        if (is_file($file)) {
            $this->account = json_decode((string) file_get_contents($file), true) ?: null;
        }
    }

    public function enabled(): bool
    {
        return isset($this->account['private_key'], $this->account['client_email'], $this->account['project_id']);
    }

    /**
     * Verified claims of a Google sign-in token, or null. The app sends this one, not a Firebase token.
     * Only tokens made for a sign-in client of our own project count.
     */
    public function verifyGoogleToken(string $token): ?array
    {
        $number = (string) Setting::get('firebase_project_number');
        if ($number === '') {
            return null;
        }
        $claims = $this->claims($token, 'google-jwks', self::GOOGLE_JWKS);
        $valid = $claims && in_array($claims['iss'] ?? null, ['https://accounts.google.com', 'accounts.google.com'], true)
            && is_string($claims['aud'] ?? null) && str_starts_with($claims['aud'], "{$number}-");

        return $valid ? $claims : null;
    }

    /** The same for Sign in with Apple. */
    public function verifyAppleToken(string $token, ?string $nonce): ?array
    {
        $claims = $this->claims($token, 'apple-jwks', self::APPLE_JWKS);
        $valid = $claims && ($claims['iss'] ?? null) === 'https://appleid.apple.com' && ($claims['aud'] ?? null) === self::APPLE_APP
            && filled($nonce) && hash_equals(hash('sha256', $nonce), (string) ($claims['nonce'] ?? ''));

        return $valid ? $claims : null;
    }

    private function claims(string $token, string $cache, string $url): ?array
    {
        try {
            $keys = Cache::remember($cache, 3600, fn () => Http::timeout(5)->get($url)->throw()->json());

            return json_decode(json_encode(JWT::decode($token, JWK::parseKeySet($keys, 'RS256'))), true);
        } catch (Throwable $e) {
            Log::info('Sign-in token rejected: '.$e->getMessage());

            return null;
        }
    }

    public function notifyTopic(string $topic, string $title, string $body, array $data = []): bool
    {
        $message = ['topic' => $topic, 'notification' => compact('title', 'body')];
        if ($data) {
            $message['data'] = array_map('strval', $data);
        }

        return $this->send(fn ($http) => $http->post(
            "https://fcm.googleapis.com/v1/projects/{$this->account['project_id']}/messages:send",
            ['message' => $message]
        ));
    }

    /** Never lets a push problem break an order. */
    private function send(callable $call): bool
    {
        if (! $this->enabled()) {
            return false;
        }
        try {
            $call(Http::timeout(5)->withToken($this->accessToken()))->throw();

            return true;
        } catch (Throwable $e) {
            Log::warning('Firebase call failed: '.$e->getMessage());

            return false;
        }
    }

    private function accessToken(): string
    {
        return Cache::remember('firebase-access-token', 3000, fn () => Http::asForm()->timeout(5)->post('https://oauth2.googleapis.com/token', [
            'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
            'assertion' => JWT::encode([
                'iss' => $this->account['client_email'],
                'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
                'aud' => 'https://oauth2.googleapis.com/token',
                'iat' => time(),
                'exp' => time() + 3600,
            ], $this->account['private_key'], 'RS256'),
        ])->throw()->json('access_token'));
    }
}
