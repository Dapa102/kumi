<?php

namespace Tests\Feature;

use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class AdminPanelTest extends TestCase
{
    private function adminSession(): array
    {
        return [
            'admin_token' => 'jwt-token',
            'admin_user' => [
                'id' => 1,
                'email' => 'admin@example.com',
                'name' => 'Admin Kumi',
                'role' => 'admin',
            ],
        ];
    }

    private function userPayload(): array
    {
        return [
            'id' => 2,
            'email' => 'rani@example.com',
            'name' => 'Rani',
            'picture_url' => null,
            'role' => 'user',
            'is_active' => true,
            'current_streak' => 3,
            'created_at' => '2026-12-01T08:00:00Z',
            'last_login_at' => null,
            'total_tasks' => 5,
            'completed_tasks' => 3,
        ];
    }

    public function test_user_list_forwards_filters_and_renders_rows(): void
    {
        Http::fake([
            '*/api/v1/admin/users*' => Http::response([
                'items' => [$this->userPayload()],
                'total' => 1,
            ]),
        ]);

        $response = $this->withSession($this->adminSession())
            ->get('/admin/users?q=rani&role=user&active=1');

        $response->assertOk();
        $response->assertSee('Rani');
        $response->assertSee('rani@example.com');
        $response->assertSee('Menampilkan 1–1 dari 1', false);

        Http::assertSent(function (Request $request) {
            $query = [];
            parse_str((string) parse_url($request->url(), PHP_URL_QUERY), $query);

            return str_starts_with($request->url(), 'http://127.0.0.1:8000/api/v1/admin/users')
                && $query['q'] === 'rani'
                && $query['role'] === 'user'
                && $query['active'] === 'true';
        });
    }

    public function test_user_detail_shows_profile_and_recent_tasks(): void
    {
        Http::fake([
            '*/api/v1/admin/users/2' => Http::response([
                ...$this->userPayload(),
                'recent_tasks' => [[
                    'id' => 9,
                    'user_id' => 2,
                    'user_email' => 'rani@example.com',
                    'user_name' => 'Rani',
                    'title' => 'Minum air',
                    'description' => null,
                    'due_time' => '2026-12-12T09:00:00Z',
                    'is_completed' => false,
                    'completed_at' => null,
                    'created_at' => '2026-12-11T09:00:00Z',
                    'updated_at' => '2026-12-11T09:00:00Z',
                ]],
            ]),
        ]);

        $response = $this->withSession($this->adminSession())->get('/admin/users/2');

        $response->assertOk();
        $response->assertSee('Rani');
        $response->assertSee('Minum air');
    }

    public function test_user_update_sends_patch_to_api(): void
    {
        Http::fake([
            '*/api/v1/admin/users/2' => Http::response([
                ...$this->userPayload(),
                'is_active' => false,
            ]),
        ]);

        $response = $this->withSession($this->adminSession())
            ->patch('/admin/users/2', ['is_active' => '0']);

        $response->assertRedirect(route('admin.users.index'));
        $response->assertSessionHas('status');

        Http::assertSent(fn (Request $request) => $request->method() === 'PATCH'
            && $request->data() === ['is_active' => false]);
    }

    public function test_forbidden_business_rule_keeps_admin_session(): void
    {
        Http::fake([
            '*/api/v1/admin/users/2' => Http::response([
                'detail' => [
                    'code' => 'FORBIDDEN',
                    'message' => 'Tidak dapat menurunkan atau menonaktifkan akun sendiri.',
                ],
            ], 403),
        ]);

        $response = $this->from('/admin/users')
            ->withSession($this->adminSession())
            ->patch('/admin/users/2', ['role' => 'user']);

        $response->assertRedirect('/admin/users');
        $response->assertSessionHasErrors([
            'api' => 'Tidak dapat menurunkan atau menonaktifkan akun sendiri.',
        ]);
        $response->assertSessionHas('admin_token', 'jwt-token');
    }

    public function test_task_list_and_delete(): void
    {
        Http::fake([
            '*/api/v1/admin/tasks*' => Http::response([
                'items' => [[
                    'id' => 4,
                    'user_id' => 2,
                    'user_email' => 'rani@example.com',
                    'user_name' => 'Rani',
                    'title' => 'Olahraga pagi',
                    'description' => 'Jalan 20 menit',
                    'due_time' => '2026-12-12T09:00:00Z',
                    'is_completed' => false,
                    'completed_at' => null,
                    'created_at' => '2026-12-11T09:00:00Z',
                    'updated_at' => '2026-12-11T09:00:00Z',
                ]],
                'total' => 1,
            ]),
            '*/api/v1/admin/tasks/4' => Http::response([], 204),
        ]);

        $this->withSession($this->adminSession())
            ->get('/admin/tasks?status=pending')
            ->assertOk()
            ->assertSee('Olahraga pagi');

        $this->withSession($this->adminSession())
            ->delete('/admin/tasks/4')
            ->assertRedirect(route('admin.tasks.index'))
            ->assertSessionHas('status');

        Http::assertSent(fn (Request $request) => $request->method() === 'DELETE'
            && str_ends_with($request->url(), '/api/v1/admin/tasks/4'));
    }

    public function test_achievement_create_validates_and_posts(): void
    {
        Http::fake([
            '*/api/v1/admin/achievements' => Http::response(['id' => 3, 'code' => 'task_10'], 201),
        ]);

        $payload = [
            'code' => 'task_10',
            'name' => 'Sepuluh Tugas',
            'description' => 'Selesaikan 10 tugas',
            'icon' => 'badge_ten',
            'criteria_type' => 'total_completed',
            'criteria_value' => 10,
        ];

        $invalid = $this->withSession($this->adminSession())
            ->from('/admin/achievements/create')
            ->post('/admin/achievements', ['code' => 'Bad Code']);
        $invalid->assertRedirect('/admin/achievements/create');
        $invalid->assertSessionHasErrors(['code', 'name', 'description', 'icon', 'criteria_type', 'criteria_value']);

        $response = $this->withSession($this->adminSession())
            ->post('/admin/achievements', $payload);

        $response->assertRedirect(route('admin.achievements.index'));
        $response->assertSessionHas('status');

        Http::assertSent(fn (Request $request) => $request->method() === 'POST'
            && $request->data()['code'] === 'task_10');
    }

    public function test_dialog_create_and_toggle_status(): void
    {
        Http::fake([
            '*/api/v1/admin/dialogs' => Http::response(['id' => 5], 201),
        ]);

        $response = $this->withSession($this->adminSession())->post('/admin/dialogs', [
            'context' => 'morning',
            'text' => 'Pagi, mari mulai dengan satu langkah kecil.',
        ]);

        $response->assertRedirect(route('admin.dialogs.index'));

        Http::assertSent(fn (Request $request) => $request->method() === 'POST'
            && $request->data()['is_active'] === false);
    }

    public function test_expired_api_token_clears_session_and_returns_to_login(): void
    {
        Http::fake([
            '*/api/v1/admin/overview' => Http::response([
                'detail' => ['code' => 'UNAUTHORIZED', 'message' => 'Sesi berakhir.'],
            ], 401),
        ]);

        $response = $this->withSession($this->adminSession())->get('/admin');

        $response->assertRedirect(route('admin.login'));
        $response->assertSessionMissing('admin_token');
    }
}
