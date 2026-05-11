<?php

declare(strict_types=1);

namespace App\Infrastructure\Sms;

use App\Contracts\SmsSender;
use Illuminate\Support\Facades\Log;

class LogSmsSender implements SmsSender
{
    public function send(string $phone, string $message): void
    {
        // Infrastructure placeholder adapter.
        Log::info('SMS notification queued.', [
            'provider' => config('services.sms.provider', 'log'),
            'phone' => $phone,
            'message' => $message,
        ]);
    }
}
