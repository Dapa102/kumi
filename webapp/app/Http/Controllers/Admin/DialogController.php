<?php

namespace App\Http\Controllers\Admin;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class DialogController extends AdminController
{
    private const CONTEXTS = ['morning', 'afternoon', 'night', 'task_done', 'idle'];

    public function index(): View
    {
        $dialogs = $this->api()->get('/api/v1/admin/dialogs');

        return view('admin.dialogs.index', [
            'dialogs' => $dialogs,
            'contexts' => self::CONTEXTS,
        ]);
    }

    public function create(): View
    {
        return view('admin.dialogs.form', [
            'dialog' => null,
            'contexts' => self::CONTEXTS,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $this->api()->post('/api/v1/admin/dialogs', $this->validated($request));

        return redirect()
            ->route('admin.dialogs.index')
            ->with('status', 'Dialog berhasil ditambahkan.');
    }

    public function edit(int $dialog): View
    {
        $dialogs = $this->api()->get('/api/v1/admin/dialogs');
        $record = collect($dialogs)->firstWhere('id', $dialog);
        abort_if($record === null, 404);

        return view('admin.dialogs.form', [
            'dialog' => $record,
            'contexts' => self::CONTEXTS,
        ]);
    }

    public function update(Request $request, int $dialog): RedirectResponse
    {
        $this->api()->put("/api/v1/admin/dialogs/{$dialog}", $this->validated($request));

        return redirect()
            ->route('admin.dialogs.index')
            ->with('status', 'Dialog berhasil diperbarui.');
    }

    public function destroy(int $dialog): RedirectResponse
    {
        $this->api()->delete("/api/v1/admin/dialogs/{$dialog}");

        return redirect()
            ->route('admin.dialogs.index')
            ->with('status', 'Dialog berhasil dihapus.');
    }

    /**
     * @return array<string, mixed>
     */
    private function validated(Request $request): array
    {
        $data = $request->validate([
            'context' => ['required', 'in:'.implode(',', self::CONTEXTS)],
            'text' => ['required', 'string', 'max:255'],
        ]);

        $data['is_active'] = $request->boolean('is_active');

        return $data;
    }
}
