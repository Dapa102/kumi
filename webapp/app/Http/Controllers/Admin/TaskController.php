<?php

namespace App\Http\Controllers\Admin;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class TaskController extends AdminController
{
    public function index(Request $request): View
    {
        $status = (string) $request->query('status', 'all');
        if (! in_array($status, ['all', 'pending', 'completed'], true)) {
            $status = 'all';
        }

        $query = array_filter([
            'q' => trim((string) $request->query('q', '')),
            'status' => $status,
            'limit' => self::PER_PAGE,
            'offset' => ($this->currentPage() - 1) * self::PER_PAGE,
        ], fn ($value) => $value !== null && $value !== '');

        $result = $this->api()->get('/api/v1/admin/tasks', $query);

        return view('admin.tasks.index', [
            'tasks' => $result['items'] ?? [],
            'pagination' => $this->pagination($result),
            'filters' => [
                'q' => (string) $request->query('q', ''),
                'status' => $status,
            ],
        ]);
    }

    public function destroy(int $task): RedirectResponse
    {
        $this->api()->delete("/api/v1/admin/tasks/{$task}");

        return redirect()
            ->route('admin.tasks.index')
            ->with('status', 'Tugas berhasil dihapus.');
    }
}
