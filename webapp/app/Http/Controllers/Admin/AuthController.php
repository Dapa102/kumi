<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Services\KumiApi;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

class AuthController extends Controller
{
    public function showLogin(Request $request): View|RedirectResponse
    {
        if ($request->session()->get('admin_user.role') === 'admin') {
            return redirect()->route('admin.dashboard');
        }

        return view('admin.login');
    }

    public function login(Request $request, KumiApi $api): RedirectResponse
    {
        $credentials = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ]);

        $result = $api->login($credentials['email'], $credentials['password']);
        $user = $result['user'] ?? [];
        if (($user['role'] ?? null) !== 'admin') {
            throw ValidationException::withMessages([
                'email' => 'Akun ini bukan admin. Gunakan akun dengan akses operasional.',
            ]);
        }

        $request->session()->regenerate();
        $request->session()->put('admin_token', (string) $result['access_token']);
        $request->session()->put('admin_user', $user);

        return redirect()->intended(route('admin.dashboard'));
    }

    public function logout(Request $request): RedirectResponse
    {
        $request->session()->forget(['admin_token', 'admin_user']);
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('admin.login')->with('status', 'Kamu sudah keluar dari konsol admin.');
    }
}
