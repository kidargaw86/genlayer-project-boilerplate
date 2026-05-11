<?php

declare(strict_types=1);

namespace App\Infrastructure\Sms;

use App\Contracts\SmsSender;
use Twilio\Rest\Client;

class TwilioSmsSender implements SmsSender
{
    public function send(string $phone, string $message): void
    {
        $accountSid = (string) config('services.sms.twilio.account_sid');
        $authToken = (string) config('services.sms.twilio.auth_token');
        $fromNumber = (string) config('services.sms.twilio.from_number');
        $messagingServiceSid = (string) config('services.sms.twilio.messaging_service_sid');

        if ($accountSid === '' || $authToken === '') {
            throw new \RuntimeException('Twilio credentials are not configured.');
        }

        if ($fromNumber === '' && $messagingServiceSid === '') {
            throw new \RuntimeException('Configure SMS_TWILIO_FROM_NUMBER or SMS_TWILIO_MESSAGING_SERVICE_SID.');
        }

        $to = $this->normalizeEthiopianPhone($phone);
        $client = new Client($accountSid, $authToken);

        $payload = ['body' => $message];
        if ($messagingServiceSid !== '') {
            $payload['messagingServiceSid'] = $messagingServiceSid;
        } else {
            $payload['from'] = $fromNumber;
        }

        $client->messages->create($to, $payload);
    }

    private function normalizeEthiopianPhone(string $phone): string
    {
        $trimmed = trim($phone);

        if (str_starts_with($trimmed, '+')) {
            return $trimmed;
        }

        if (str_starts_with($trimmed, '09') && strlen($trimmed) === 10) {
            return '+251'.substr($trimmed, 1);
        }

        if (str_starts_with($trimmed, '2519') && strlen($trimmed) === 12) {
            return '+'.$trimmed;
        }

        return $trimmed;
    }
}
