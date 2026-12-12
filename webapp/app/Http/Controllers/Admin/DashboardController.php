<?php

namespace App\Http\Controllers\Admin;

use Illuminate\View\View;

class DashboardController extends AdminController
{
    public function index(): View
    {
        $overview = $this->api()->get('/api/v1/admin/overview');

        return view('admin.dashboard', [
            'stats' => $overview['stats'] ?? [],
            'recentUsers' => $overview['recent_users'] ?? [],
            'recentTasks' => $overview['recent_tasks'] ?? [],
        ]);
    }
}
