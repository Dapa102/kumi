<?php

namespace Tests\Feature;

use Tests\TestCase;

class LandingTest extends TestCase
{
    public function test_landing_page_hides_admin_entry_point(): void
    {
        $response = $this->get('/');

        $response->assertOk();
        $response->assertSee('Kumi', false);
        $response->assertDontSee(route('admin.login'), false);
        $response->assertSee('Unduh APK', false);
    }

    public function test_admin_login_page_renders(): void
    {
        $response = $this->get('/admin/login');

        $response->assertOk();
        $response->assertSee('Konsol Admin Kumi', false);
        $response->assertSee('name="email"', false);
    }
}
