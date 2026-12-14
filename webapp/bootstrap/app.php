<?php

use App\Exceptions\KumiApiException;
use App\Http\Middleware\EnsureAdmin;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->alias([
            'admin' => EnsureAdmin::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );

        $exceptions->render(function (KumiApiException $exception, Request $request) {
            if (! $request->is('admin') && ! $request->is('admin/*')) {
                return null;
            }

            if ($request->routeIs('admin.login.store')) {
                return back()
                    ->withInput($request->only('email'))
                    ->withErrors(['email' => $exception->getMessage()]);
            }

            if ($exception->getStatus() === 401 || $exception->getErrorCode() === 'ACCOUNT_DISABLED') {
                $request->session()->forget(['admin_token', 'admin_user']);

                return redirect()
                    ->route('admin.login')
                    ->withErrors(['email' => $exception->getMessage()]);
            }

            $errors = ['api' => $exception->getMessage()];
            foreach ($exception->getFields() as $field => $message) {
                $errors[str_replace('.', '_', (string) $field)] = $message;
            }

            return back()->withInput()->withErrors($errors);
        });
    })->create();
