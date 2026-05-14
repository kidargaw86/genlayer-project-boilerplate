<?php

declare(strict_types=1);

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

class ChangePasswordFlowTest extends TestCase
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

    public function test_change_password_requires_authentication(): void
    {
        $this->putJson('/api/auth/password', [
            'current_password' => 'password',
            'password' => 'newpassword123',
            'password_confirmation' => 'newpassword123',
        ])->assertStatus(401);
    }

    public function test_change_password_validation_errors_use_standard_envelope(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $response = $this->withToken($token)->putJson('/api/auth/password', [
            'current_password' => 'password',
            'password' => 'short',
            'password_confirmation' => 'nomatch',
        ]);

        $this->assertStandardEnvelope($response, success: false);
        $response->assertJsonStructure(['errors' => ['password']]);
    }

    public function test_change_password_succeeds_for_logged_in_user(): void
    {
        $user = User::factory()->create([
            'password' => Hash::make('oldsecret99'),
        ]);
        $token = $user->createToken('test')->accessToken;

        $response = $this->withToken($token)->putJson('/api/auth/password', [
            'current_password' => 'oldsecret99',
            'password' => 'newpassword123',
            'password_confirmation' => 'newpassword123',
        ]);

        $this->assertStandardEnvelope($response, success: true);
        $response->assertJsonPath('message', 'Password updated successfully.');
        $response->assertJsonPath('data', null);

        $user->refresh();
        $this->assertTrue(Hash::check('newpassword123', $user->password));
    }

    public function test_change_password_rejects_incorrect_current_password(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $response = $this->withToken($token)->putJson('/api/auth/password', [
            'current_password' => 'wrong-password',
            'password' => 'newpassword123',
            'password_confirmation' => 'newpassword123',
        ]);

        $this->assertStandardEnvelope($response, success: false);
        $response->assertJsonPath('data', null);
        $response->assertJsonPath(
            'errors.current_password.0',
            'The current password is incorrect.',
        );
    }

    public function test_change_password_rejects_new_password_same_as_current(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $response = $this->withToken($token)->putJson('/api/auth/password', [
            'current_password' => 'password',
            'password' => 'password',
            'password_confirmation' => 'password',
        ]);

        $this->assertStandardEnvelope($response, success: false);
        $response->assertJsonPath('data', null);
        $response->assertJsonPath('errors.password.0', fn (string $m) => str_contains(
            $m,
            'different from your current',
        ));
    }

    public function test_change_password_requires_fields(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $response = $this->withToken($token)->putJson('/api/auth/password', []);

        $this->assertStandardEnvelope($response, success: false);
        $response->assertJsonStructure([
            'errors' => [
                'current_password',
                'password',
            ],
        ]);
    }

    private function assertStandardEnvelope(TestResponse $response, bool $success): void
    {
        $response->assertStatus(200);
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
