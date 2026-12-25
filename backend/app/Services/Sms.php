<?php

namespace App\Services;

use App\Models\Setting;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

/**
 * Sends through Twilio once its three keys are in Settings > Keys. Without them, on a development
 * computer the message goes to storage/logs/laravel.log; elsewhere sending fails clearly.
 */
class Sms
{
    public function send(string $phone, string $text): void
    {
        [$sid, $token, $from] = [Setting::get('twilio_sid'), Setting::get('twilio_token'), Setting::get('twilio_from')];
        if (filled($sid) && filled($token) && filled($from)) {
            $answer = rescue(fn () => Http::asForm()->timeout(10)->withBasicAuth($sid, $token)->post("https://api.twilio.com/2010-04-01/Accounts/{$sid}/Messages.json", ['To' => $phone, 'From' => $from, 'Body' => $text]));
            if (! $answer?->successful()) {
                Log::warning('SMS not sent: '.$answer?->json('message'));
                abort(400, 'The code could not be sent, please try again');
            }

            return;
        }
        abort_unless(app()->isLocal() || app()->runningUnitTests(), 400, 'SMS service is not set up yet');
        Log::info("SMS to {$phone}: {$text}");
    }
}
