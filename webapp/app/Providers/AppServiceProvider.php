<?php

namespace App\Providers;

use App\Services\KumiApi;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        $this->app->singleton(KumiApi::class, fn () => new KumiApi(
            baseUrl: rtrim((string) config('services.kumi.url'), '/'),
            timeout: (int) config('services.kumi.timeout', 10),
            tzOffsetMinutes: (int) config('services.kumi.tz_offset', 420),
        ));
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        //
    }
}
