<?php

namespace App\Providers;

use App\Contracts\SmsSender;
use App\Infrastructure\Sms\LogSmsSender;
use App\Infrastructure\Sms\TwilioSmsSender;
use Illuminate\Support\ServiceProvider;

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
        //
    }
}
