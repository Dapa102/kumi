<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Services\KumiApi;

abstract class AdminController extends Controller
{
    protected const PER_PAGE = 20;

    protected function api(): KumiApi
    {
        return app(KumiApi::class)->withToken((string) session('admin_token'));
    }

    protected function currentPage(): int
    {
        return max((int) request()->query('page', 1), 1);
    }

    /**
     * @param  array<string, mixed>  $result
     * @return array{page: int, perPage: int, total: int, lastPage: int}
     */
    protected function pagination(array $result): array
    {
        $total = (int) ($result['total'] ?? count($result['items'] ?? []));
        $page = $this->currentPage();

        return [
            'page' => $page,
            'perPage' => self::PER_PAGE,
            'total' => $total,
            'lastPage' => max((int) ceil($total / self::PER_PAGE), 1),
        ];
    }
}
