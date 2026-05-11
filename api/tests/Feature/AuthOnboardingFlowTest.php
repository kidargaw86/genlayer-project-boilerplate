<?php

declare(strict_types=1);

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

class AuthOnboardingFlowTest extends TestCase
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

    public function test_register_with_email_confirmation_generates_verification_token(): void
    {
        Mail::fake();
        $email = 'email-user-'.uniqid().'@example.com';
        $phone = $this->generatePhone();

        $response = $this->postJson('/api/auth/register', [
            'name' => 'Email User',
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

        $response->assertStatus(201);
        $this->assertDatabaseHas('users', [
            'email' => $email,
            'confirmation_type' => 'email',
        ]);

        $user = User::query()->where('email', $email)->firstOrFail();
        $this->assertNotNull($user->email_verification_token);
        $this->assertNotNull($user->email_verification_expires_at);
    }

    public function test_verify_email_link_marks_user_verified(): void
    {
        $token = 'verify-token-'.uniqid();
        $user = User::factory()->create([
            'email' => 'verify-link-'.uniqid().'@example.com',
            'email_verified_at' => null,
            'email_verification_token' => $token,
            'email_verification_expires_at' => now()->addMinutes(15),
        ]);

        $response = $this->get('/api/auth/verify-email-link?token='.$token);

        $response->assertStatus(200);
        $response->assertSeeText('Email verified successfully');

        $user->refresh();
        $this->assertNotNull($user->email_verified_at);
        $this->assertNull($user->email_verification_token);
    }

    public function test_register_with_phone_confirmation_and_verify_phone_otp(): void
    {
        $email = 'phone-user-'.uniqid().'@example.com';
        $phone = $this->generatePhone();

        $registerResponse = $this->postJson('/api/auth/register', [
            'name' => 'Phone User',
            'email' => $email,
            'confirm_email' => $email,
            'phone' => $phone,
            'role' => 'driver',
            'confirmation_type' => 'phone',
            'accepted_terms' => true,
            'password' => 'password123',
            'password_confirmation' => 'password123',
        ]);
        $registerResponse->assertStatus(201);

        $user = User::query()->where('email', $email)->firstOrFail();
        $this->assertNotNull($user->phone_otp);
        $this->assertNotNull($user->phone_otp_expires_at);

        $verifyResponse = $this->postJson('/api/auth/verify-phone', [
            'phone' => $phone,
            'otp' => $user->phone_otp,
        ]);

        $verifyResponse->assertStatus(200);
        $verifyResponse->assertJsonPath('success', true);

        $user->refresh();
        $this->assertNotNull($user->phone_verified_at);
        $this->assertNull($user->phone_otp);
    }

    public function test_login_is_blocked_after_three_failed_attempts(): void
    {
        $email = 'lockout-'.uniqid().'@example.com';
        User::factory()->create([
            'email' => $email,
            'phone' => $this->generatePhone(),
            'password' => 'password123',
            'confirmation_type' => 'email',
            'email_verified_at' => now(),
        ]);

        for ($i = 0; $i < 3; $i++) {
            $this->postJson('/api/auth/login', [
                'email' => $email,
                'password' => 'wrong-password',
            ])->assertStatus(422);
        }

        $blockedResponse = $this->postJson('/api/auth/login', [
            'email' => $email,
            'password' => 'wrong-password',
        ]);

        $blockedResponse->assertStatus(400);
        $blockedResponse->assertJsonPath('success', false);
        $blockedResponse->assertJsonPath('errors.login.0', fn (string $text) => str_contains($text, 'temporarily blocked'));
    }

    public function test_login_is_blocked_for_unverified_email_user(): void
    {
        $email = 'unverified-'.uniqid().'@example.com';
        User::factory()->create([
            'email' => $email,
            'phone' => $this->generatePhone(),
            'password' => 'password123',
            'confirmation_type' => 'email',
            'email_verified_at' => null,
        ]);

        $response = $this->postJson('/api/auth/login', [
            'email' => $email,
            'password' => 'password123',
        ]);

        $response->assertStatus(400);
        $response->assertJsonPath('success', false);
        $response->assertJsonPath('errors.email.0', 'Please verify your email before login.');
    }

    public function test_register_is_blocked_for_existing_unverified_email(): void
    {
        $email = 'existing-'.uniqid().'@example.com';
        User::factory()->create([
            'email' => $email,
            'phone' => $this->generatePhone(),
            'confirmation_type' => 'email',
            'email_verified_at' => null,
        ]);

        $response = $this->postJson('/api/auth/register', $this->makeRegisterPayload([
            'name' => 'Email User',
            'email' => $email,
            'confirm_email' => $email,
            'phone' => $this->generatePhone(),
            'confirmation_type' => 'email',
        ]));

        $response->assertStatus(409);
        $response->assertJsonPath('success', false);
        $response->assertJsonPath('data.confirmation_type', 'email');
        $response->assertJsonPath('data.email', $email);
        $response->assertJsonPath('errors.email.0', 'Email is already registered and pending verification.');
    }

    public function test_register_is_blocked_for_existing_verified_email_even_with_different_phone(): void
    {
        $email = 'verified-email-'.uniqid().'@example.com';
        User::factory()->create([
            'email' => $email,
            'phone' => $this->generatePhone(),
            'confirmation_type' => 'email',
            'email_verified_at' => now(),
        ]);

        $response = $this->postJson('/api/auth/register', $this->makeRegisterPayload([
            'name' => 'Another User',
            'email' => $email,
            'confirm_email' => $email,
            'phone' => $this->generatePhone(),
            'confirmation_type' => 'phone',
        ]));

        $response->assertStatus(422);
        $response->assertJsonPath('errors.email.0', 'This email is already registered. Please login instead.');
    }

    public function test_register_is_blocked_for_existing_verified_phone_even_with_different_email(): void
    {
        $phone = $this->generatePhone();
        User::factory()->create([
            'email' => 'owner-'.uniqid().'@example.com',
            'phone' => $phone,
            'confirmation_type' => 'phone',
            'phone_verified_at' => now(),
        ]);

        $newEmail = 'new-owner-'.uniqid().'@example.com';
        $response = $this->postJson('/api/auth/register', $this->makeRegisterPayload([
            'name' => 'Another User',
            'email' => $newEmail,
            'confirm_email' => $newEmail,
            'phone' => $phone,
            'role' => 'driver',
            'client_type' => null,
            'confirmation_type' => 'phone',
        ]));

        $response->assertStatus(422);
        $response->assertJsonPath('errors.phone.0', 'This phone is already registered. Please login instead.');
    }

    private function generatePhone(): string
    {
        return '09'.str_pad((string) random_int(0, 99999999), 8, '0', STR_PAD_LEFT);
    }

    private function makeRegisterPayload(array $overrides = []): array
    {
        return array_merge([
            'name' => 'Default User',
            'email' => 'default-'.uniqid().'@example.com',
            'confirm_email' => 'default-'.uniqid().'@example.com',
            'phone' => $this->generatePhone(),
            'role' => 'client',
            'client_type' => 'shop',
            'confirmation_type' => 'email',
            'accepted_terms' => true,
            'password' => 'password123',
            'password_confirmation' => 'password123',
        ], $overrides);
    }
}
