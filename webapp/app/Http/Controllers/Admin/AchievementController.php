<?php

namespace App\Http\Controllers\Admin;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class AchievementController extends AdminController
{
    public function index(): View
    {
        $achievements = $this->api()->get('/api/v1/admin/achievements');

        return view('admin.achievements.index', [
            'achievements' => $achievements,
        ]);
    }

    public function create(): View
    {
        return view('admin.achievements.form', [
            'achievement' => null,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $this->api()->post('/api/v1/admin/achievements', $this->validated($request));

        return redirect()
            ->route('admin.achievements.index')
            ->with('status', 'Badge berhasil ditambahkan.');
    }

    public function edit(int $achievement): View
    {
        $achievements = $this->api()->get('/api/v1/admin/achievements');
        $record = collect($achievements)->firstWhere('id', $achievement);
        abort_if($record === null, 404);

        return view('admin.achievements.form', [
            'achievement' => $record,
        ]);
    }

    public function update(Request $request, int $achievement): RedirectResponse
    {
        $this->api()->put(
            "/api/v1/admin/achievements/{$achievement}",
            $this->validated($request),
        );

        return redirect()
            ->route('admin.achievements.index')
            ->with('status', 'Badge berhasil diperbarui.');
    }

    public function destroy(int $achievement): RedirectResponse
    {
        $this->api()->delete("/api/v1/admin/achievements/{$achievement}");

        return redirect()
            ->route('admin.achievements.index')
            ->with('status', 'Badge berhasil dihapus.');
    }

    /**
     * @return array<string, mixed>
     */
    private function validated(Request $request): array
    {
        return $request->validate([
            'code' => ['required', 'string', 'min:3', 'max:50', 'regex:/^[a-z0-9_]+$/'],
            'name' => ['required', 'string', 'max:100'],
            'description' => ['required', 'string', 'max:255'],
            'icon' => ['required', 'string', 'max:50'],
            'criteria_type' => ['required', 'in:total_completed,streak'],
            'criteria_value' => ['required', 'integer', 'min:1', 'max:1000000'],
        ]);
    }
}
