<?php

namespace App\Providers;

use App\Contracts\SmsSender;
use App\Infrastructure\Sms\LogSmsSender;
use App\Infrastructure\Sms\TwilioSmsSender;
use Carbon\CarbonInterval;
use Illuminate\Support\ServiceProvider;
use Laravel\Passport\Passport;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        $this->app->bind(SmsSender::class, function () {
            $provider = (string) config('services.sms.provider', 'log');

            return match ($provider) {
                'twilio' => new TwilioSmsSender(),
                default => new LogSmsSender(),
            };
        });
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        $accessMinutes = (int) config('services.passport.access_token_ttl_minutes', 60);
        $refreshDays = (int) config('services.passport.refresh_token_ttl_days', 3);
        $personalMinutes = (int) config(
            'services.passport.personal_access_token_ttl_minutes',
            60,
        );

        Passport::tokensExpireIn(CarbonInterval::minutes(max(1, $accessMinutes)));
        Passport::refreshTokensExpireIn(CarbonInterval::days(max(1, $refreshDays)));
        Passport::personalAccessTokensExpireIn(
            CarbonInterval::minutes(max(1, $personalMinutes)),
        );
    }
}
