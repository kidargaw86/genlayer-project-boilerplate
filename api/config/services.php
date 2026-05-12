<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Third Party Services
    |--------------------------------------------------------------------------
    |
    | This file is for storing the credentials for third party services such
    | as Mailgun, Postmark, AWS and more. This file provides the de facto
    | location for this type of information, allowing packages to have
    | a conventional file to locate the various service credentials.
    |
    */

    'mailgun' => [
        'domain' => env('MAILGUN_DOMAIN'),
        'secret' => env('MAILGUN_SECRET'),
        'endpoint' => env('MAILGUN_ENDPOINT', 'api.mailgun.net'),
        'scheme' => 'https',
    ],

    'postmark' => [
        'token' => env('POSTMARK_TOKEN'),
    ],

    'ses' => [
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION', 'us-east-1'),
    ],

    'sms' => [
        'provider' => env('SMS_PROVIDER', 'log'),
        'api_key' => env('SMS_API_KEY'),
        'sender_id' => env('SMS_SENDER_ID', 'GENBO'),
        'twilio' => [
            'account_sid' => env('SMS_TWILIO_ACCOUNT_SID'),
            'auth_token' => env('SMS_TWILIO_AUTH_TOKEN'),
            'from_number' => env('SMS_TWILIO_FROM_NUMBER'),
            'messaging_service_sid' => env('SMS_TWILIO_MESSAGING_SERVICE_SID'),
        ],
    ],

    /*
    |--------------------------------------------------------------------------
    | Passport (password + refresh grants)
    |--------------------------------------------------------------------------
    |
    | Create a password grant client: php artisan passport:client --password
    | Then set the ID and secret here. When both are set, login returns
    | refresh_token and POST /api/auth/refresh can mint new access tokens.
    |
    | Token lifetimes (override via .env):
    |   PASSPORT_ACCESS_TOKEN_TTL_MINUTES
    |   PASSPORT_REFRESH_TOKEN_TTL_DAYS
    |   PASSPORT_PERSONAL_ACCESS_TOKEN_TTL_MINUTES (createToken fallback)
    |
    */
    'passport' => [
        'password_client_id' => env('PASSPORT_PASSWORD_CLIENT_ID'),
        'password_client_secret' => env('PASSPORT_PASSWORD_CLIENT_SECRET'),
        'access_token_ttl_minutes' => max(
            1,
            (int) env('PASSPORT_ACCESS_TOKEN_TTL_MINUTES', 60),
        ),
        'refresh_token_ttl_days' => max(
            1,
            (int) env('PASSPORT_REFRESH_TOKEN_TTL_DAYS', 3),
        ),
        'personal_access_token_ttl_minutes' => max(
            1,
            (int) env('PASSPORT_PERSONAL_ACCESS_TOKEN_TTL_MINUTES', 60),
        ),
    ],

];
