<?php

declare(strict_types=1);

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

class ApiResponseContractTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->artisan('passport:keys', ['--force' => true]);
        $this->artisan('passport:client', [
            '--personal' => true,
            '--name' => 'Test Personal Access Client',
            '--no-interaction' => true,
        ]);
    }

    public function test_health_endpoint_uses_standard_response_contract(): void
    {
        $response = $this->getJson('/api/health');

        $this->assertContract($response, true, 200);
        $response->assertJsonPath('message', 'Health check successful.');
        $response->assertJsonPath('data.status', 'ok');
        $response->assertJsonPath('data.service', 'laravel-api');
    }

    public function test_register_success_uses_standard_response_contract(): void
    {
        $email = 'jane-'.uniqid().'@example.com';
        $phone = '09'.str_pad((string) random_int(0, 99999999), 8, '0', STR_PAD_LEFT);

        $response = $this->postJson('/api/auth/register', [
            'name' => 'Jane Doe',
            'email' => $email,
            'confirm_email' => $email,
            'phone' => $phone,
            'role' => 'client',
            'client_type' => 'shop',
            'confirmation_type' => 'email',
            'accepted_terms' => true,
            'password' => 'password123',
            'password_confirmation' => 'password123',
        ]);

        $this->assertContract($response, true, 201);
        $response->assertJsonPath('data.user.email', $email);
        $response->assertJsonStructure([
            'data' => ['user'],
        ]);
    }

    public function test_register_validation_error_uses_standard_error_contract(): void
    {
        $response = $this->postJson('/api/auth/register', [
            'name' => '',
            'email' => 'invalid-email',
            'confirm_email' => 'invalid-email-2',
            'phone' => '123',
            'role' => 'invalid',
            'confirmation_type' => 'invalid',
            'accepted_terms' => false,
            'password' => '123',
            'password_confirmation' => 'not-matching',
        ]);

        $this->assertContract($response, false, 200);
        $response->assertJsonStructure([
            'errors' => ['name', 'email', 'password'],
        ]);
        $firstError = collect($response->json('errors'))->flatten()->first();
        $response->assertJsonPath('message', $firstError);
    }

    public function test_login_and_me_endpoint_follow_standard_contract(): void
    {
        $email = 'login-'.uniqid().'@example.com';
        $phone = '09'.str_pad((string) random_int(0, 99999999), 8, '0', STR_PAD_LEFT);

        User::factory()->create([
            'name' => 'Login User',
            'email' => $email,
            'phone' => $phone,
            'password' => 'password123',
        ]);

        $loginResponse = $this->postJson('/api/auth/login', [
            'email' => $email,
            'password' => 'password123',
        ]);

        $this->assertContract($loginResponse, true, 200);
        $token = (string) $loginResponse->json('data.token');

        $meResponse = $this->withToken($token)->getJson('/api/auth/me');

        $this->assertContract($meResponse, true, 200);
        $meResponse->assertJsonPath('data.email', $email);
    }

    private function assertContract(TestResponse $response, bool $success, int $status): void
    {
        $response->assertStatus($status);
        $response->assertJsonStructure([
            'success',
            'message',
            'data',
            'errors',
            'meta' => ['timestamp', 'api_version'],
        ]);
        $response->assertJsonPath('success', $success);
    }
}
