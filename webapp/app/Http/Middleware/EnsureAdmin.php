<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureAdmin
{
    /**
     * @param  Closure(Request): Response  $next
     */
    public function handle(Request $request, Closure $next): Response
    {
        $token = $request->session()->get('admin_token');
        $user = $request->session()->get('admin_user');

        if (! is_string($token) || $token === '' || ! is_array($user) || ($user['role'] ?? null) !== 'admin') {
            $request->session()->forget(['admin_token', 'admin_user']);

            return redirect()
                ->route('admin.login')
                ->withErrors(['email' => 'Silakan masuk dengan akun admin.']);
        }

        return $next($request);
    }
}
