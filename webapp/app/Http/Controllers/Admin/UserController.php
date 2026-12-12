<?php

namespace App\Http\Controllers\Admin;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class UserController extends AdminController
{
    public function index(Request $request): View
    {
        $query = array_filter([
            'q' => trim((string) $request->query('q', '')),
            'role' => in_array($request->query('role'), ['user', 'admin'], true)
                ? $request->query('role')
                : null,
            'limit' => self::PER_PAGE,
            'offset' => ($this->currentPage() - 1) * self::PER_PAGE,
        ], fn ($value) => $value !== null && $value !== '');

        $active = $request->query('active');
        if ($active === '1' || $active === '0') {
            $query['active'] = $active === '1' ? 'true' : 'false';
        }

        $result = $this->api()->get('/api/v1/admin/users', $query);

        return view('admin.users.index', [
            'users' => $result['items'] ?? [],
            'pagination' => $this->pagination($result),
            'filters' => [
                'q' => (string) $request->query('q', ''),
                'role' => (string) $request->query('role', ''),
                'active' => (string) $request->query('active', ''),
            ],
        ]);
    }

    public function show(int $user): View
    {
        $detail = $this->api()->get("/api/v1/admin/users/{$user}");

        return view('admin.users.show', ['user' => $detail]);
    }

    public function update(Request $request, int $user): RedirectResponse
    {
        $data = $request->validate([
            'role' => ['sometimes', 'in:user,admin'],
            'is_active' => ['sometimes', 'boolean'],
        ]);

        if (! array_key_exists('role', $data) && ! array_key_exists('is_active', $data)) {
            return back()->withErrors(['api' => 'Pilih minimal satu perubahan.']);
        }

        $payload = [];
        if (array_key_exists('role', $data)) {
            $payload['role'] = $data['role'];
        }
        if (array_key_exists('is_active', $data)) {
            $payload['is_active'] = (bool) $data['is_active'];
        }

        $updated = $this->api()->patch("/api/v1/admin/users/{$user}", $payload);

        return redirect()
            ->route('admin.users.index')
            ->with('status', 'Pengguna '.$updated['name'].' berhasil diperbarui.');
    }
}
