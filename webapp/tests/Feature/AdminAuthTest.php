<?php

namespace Tests\Feature;

use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class AdminAuthTest extends TestCase
{
    private function adminUser(): array
    {
        return [
            'id' => 7,
            'email' => 'admin@example.com',
            'name' => 'Admin Kumi',
            'role' => 'admin',
            'is_active' => true,
            'current_streak' => 3,
        ];
    }

    public function test_guest_is_redirected_to_login(): void
    {
        $response = $this->get('/admin');

        $response->assertRedirect(route('admin.login'));
    }

    public function test_non_admin_account_is_rejected(): void
    {
        Http::fake([
            '*/api/v1/auth/login' => Http::response([
                'access_token' => 'user-token',
                'user' => ['id' => 2, 'email' => 'rani@example.com', 'name' => 'Rani', 'role' => 'user'],
            ]),
        ]);

        $response = $this->from('/admin/login')->post('/admin/login', [
            'email' => 'rani@example.com',
            'password' => 'rahasia123',
        ]);

        $response->assertRedirect('/admin/login');
        $response->assertSessionHasErrors('email');
        $response->assertSessionMissing('admin_token');
    }

    public function test_admin_login_stores_server_side_session(): void
    {
        Http::fake([
            '*/api/v1/auth/login' => Http::response([
                'access_token' => 'jwt-token',
                'user' => $this->adminUser(),
            ]),
            '*/api/v1/admin/overview' => Http::response([
                'stats' => [
                    'total_users' => 10,
                    'active_users' => 8,
                    'admin_users' => 1,
                    'new_users_7d' => 3,
                    'active_users_7d' => 5,
                    'total_tasks' => 20,
                    'completed_tasks' => 12,
                    'pending_tasks' => 8,
                    'completion_rate' => 0.6,
                    'completed_today' => 2,
                    'total_achievements' => 4,
                    'total_dialogs' => 6,
                ],
                'recent_users' => [],
                'recent_tasks' => [],
            ]),
        ]);

        $response = $this->post('/admin/login', [
            'email' => 'admin@example.com',
            'password' => 'super-secret-123',
        ]);

        $response->assertRedirect(route('admin.dashboard'));
        $response->assertSessionHas('admin_token', 'jwt-token');
        $response->assertSessionHas('admin_user.role', 'admin');

        $this->get('/admin')
            ->assertOk()
            ->assertSee('10')
            ->assertSee('60.0%', false);
    }

    public function test_logout_clears_session(): void
    {
        $response = $this
            ->withSession([
                'admin_token' => 'jwt-token',
                'admin_user' => $this->adminUser(),
            ])
            ->post('/admin/logout');

        $response->assertRedirect(route('admin.login'));
        $response->assertSessionMissing('admin_token');
        $response->assertSessionMissing('admin_user');
    }

    public function test_disabled_account_error_is_surfaced_on_login(): void
    {
        Http::fake([
            '*/api/v1/auth/login' => Http::response([
                'detail' => [
                    'code' => 'ACCOUNT_DISABLED',
                    'message' => 'Akun ini dinonaktifkan.',
                ],
            ], 403),
        ]);

        $response = $this->from('/admin/login')->post('/admin/login', [
            'email' => 'mati@example.com',
            'password' => 'rahasia123',
        ]);

        $response->assertRedirect('/admin/login');
        $response->assertSessionHasErrors(['email' => 'Akun ini dinonaktifkan.']);
    }

    public function test_api_token_is_sent_to_admin_endpoints(): void
    {
        Http::fake([
            '*/api/v1/admin/overview' => Http::response([
                'stats' => [],
                'recent_users' => [],
                'recent_tasks' => [],
            ]),
        ]);

        $this->withSession([
            'admin_token' => 'jwt-token',
            'admin_user' => $this->adminUser(),
        ])->get('/admin');

        Http::assertSent(fn (Request $request) => $request->hasHeader('Authorization', 'Bearer jwt-token')
            && $request->hasHeader('X-Timezone-Offset', '420'));
    }
}
