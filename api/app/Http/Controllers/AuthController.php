<?php

declare(strict_types=1);

namespace App\Http\Controllers;

use App\Contracts\SmsSender;
use App\Models\User;
use Illuminate\Contracts\Http\Kernel;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Illuminate\Support\Facades\Validator;

class AuthController extends Controller
{
    public function __construct(
        private readonly SmsSender $smsSender
    ) {
    }

    public function register(Request $request): JsonResponse
    {
        $existingByEmail = User::query()->where('email', $request->input('email'))->first();
        if ($existingByEmail) {
            if ($existingByEmail->confirmation_type === 'email' && $existingByEmail->email_verified_at === null) {
                return $this->respond(
                    false,
                    'This email is already registered but not yet verified.',
                    [
                        'confirmation_type' => 'email',
                        'email' => $existingByEmail->email,
                        'phone' => $existingByEmail->phone,
                        'resend_endpoint' => '/api/auth/resend-confirmation',
                    ],
                    [
                        'email' => ['Email is already registered and pending verification.'],
                    ],
                    409
                );
            }

            return $this->validationError([
                'email' => ['This email is already registered. Please login instead.'],
            ], 'Registration failed.');
        }

        $existingByPhone = User::query()->where('phone', $request->input('phone'))->first();
        if ($existingByPhone) {
            if ($existingByPhone->confirmation_type === 'phone' && $existingByPhone->phone_verified_at === null) {
                return $this->respond(
                    false,
                    'This phone is already registered but not yet verified.',
                    [
                        'confirmation_type' => 'phone',
                        'email' => $existingByPhone->email,
                        'phone' => $existingByPhone->phone,
                        'resend_endpoint' => '/api/auth/resend-confirmation',
                    ],
                    [
                        'phone' => ['Phone is already registered and pending verification.'],
                    ],
                    409
                );
            }

            return $this->validationError([
                'phone' => ['This phone is already registered. Please login instead.'],
            ], 'Registration failed.');
        }

        $validated = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'confirm_email' => ['required', 'string', 'email', 'same:email'],
            'email' => ['required', 'string', 'email', 'max:255', 'unique:users,email'],
            'phone' => ['required', 'regex:/^(\+2519\d{8}|09\d{8})$/', 'unique:users,phone'],
            'role' => ['required', Rule::in(['client', 'driver', 'distributor'])],
            'client_type' => [
                Rule::requiredIf(fn () => $request->string('role')->toString() === 'client'),
                'nullable',
                Rule::in(['shop', 'individual']),
            ],
            'confirmation_type' => ['required', Rule::in(['email', 'phone'])],
            'accepted_terms' => ['required', 'accepted'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ]);

        $emailVerificationToken = null;
        $emailVerificationExpiresAt = null;
        $phoneOtp = null;
        $phoneOtpExpiresAt = null;

        if ($validated['confirmation_type'] === 'email') {
            $emailVerificationToken = Str::uuid()->toString();
            $emailVerificationExpiresAt = now()->addMinutes(15);
        } else {
            $phoneOtp = (string) random_int(100000, 999999);
            $phoneOtpExpiresAt = now()->addMinutes(3);
        }

        $user = User::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'phone' => $validated['phone'],
            'password' => $validated['password'],
            'is_active' => true,
            'role' => $validated['role'],
            'client_type' => $validated['role'] === 'client' ? $validated['client_type'] : null,
            'confirmation_type' => $validated['confirmation_type'],
            'email_verification_token' => $emailVerificationToken,
            'email_verification_expires_at' => $emailVerificationExpiresAt,
            'phone_otp' => $phoneOtp,
            'phone_otp_expires_at' => $phoneOtpExpiresAt,
            'email_verified_at' => null,
        ]);

        if ($validated['confirmation_type'] === 'email' && $emailVerificationToken !== null) {
            $this->sendEmailConfirmation($user, $emailVerificationToken, $emailVerificationExpiresAt);
        }

        if ($validated['confirmation_type'] === 'phone' && $phoneOtp !== null) {
            $this->sendPhoneOtp($user, $phoneOtp, $phoneOtpExpiresAt);
        }

        return $this->created([
            'user' => $user,
        ], 'User registered successfully. Verification instructions sent.');
    }

    public function login(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ]);

        $throttleKey = $this->throttleKey($validated['email'], $request->ip());
        if (RateLimiter::tooManyAttempts($throttleKey, 3)) {
            $seconds = RateLimiter::availableIn($throttleKey);
            return $this->badRequest(
                "Too many failed login attempts. Try again in {$seconds} seconds.",
                ['login' => ["Login temporarily blocked for {$seconds} seconds."]]
            );
        }

        $user = User::query()->where('email', $validated['email'])->first();

        if (! $user || ! Hash::check($validated['password'], $user->password)) {
            RateLimiter::hit($throttleKey, 15 * 60);
            return $this->validationError([
                'email' => ['The provided credentials are incorrect.'],
            ]);
        }

        if (! $user->is_active) {
            return $this->badRequest('Your account is inactive.', [
                'account' => ['Account is disabled.'],
            ]);
        }

        if ($user->confirmation_type === 'phone' && $user->phone_verified_at === null) {
            return $this->badRequest('Phone verification is required before login.', [
                'phone' => ['Please verify your phone with OTP first.'],
            ]);
        }

        if ($user->confirmation_type === 'email' && $user->email_verified_at === null) {
            return $this->badRequest('Email verification is required before login.', [
                'email' => ['Please verify your email before login.'],
            ]);
        }

        RateLimiter::clear($throttleKey);

        if ($this->passwordGrantConfigured()) {
            $oauth = self::dispatchOAuthTokenRequest([
                'grant_type' => 'password',
                'client_id' => (string) config('services.passport.password_client_id'),
                'client_secret' => (string) config('services.passport.password_client_secret'),
                'username' => $validated['email'],
                'password' => $validated['password'],
                'scope' => '',
            ]);

            if ($oauth['status'] !== 200 || ! isset($oauth['body']['access_token'])) {
                return $this->serverError(
                    'Unable to issue an access token. Check Passport password client configuration.',
                );
            }

            $body = $oauth['body'];

            return $this->ok([
                'user' => $user,
                'token' => $body['access_token'],
                'refresh_token' => $body['refresh_token'] ?? null,
                'expires_in' => $body['expires_in'] ?? null,
                'token_type' => $body['token_type'] ?? 'Bearer',
            ], 'Login successful.');
        }

        $token = $user->createToken('auth-token')->accessToken;

        return $this->ok([
            'user' => $user,
            'token' => $token,
            'token_type' => 'Bearer',
        ], 'Login successful.');
    }

    public function refresh(Request $request): JsonResponse
    {
        if (! $this->passwordGrantConfigured()) {
            return $this->badRequest(
                'Token refresh is not configured.',
                [
                    'refresh_token' => [
                        'Refresh is unavailable. Please sign in again.',
                    ],
                ],
            );
        }

        $validated = $request->validate([
            'refresh_token' => ['required', 'string'],
        ]);

        $oauth = self::dispatchOAuthTokenRequest([
            'grant_type' => 'refresh_token',
            'refresh_token' => $validated['refresh_token'],
            'client_id' => (string) config('services.passport.password_client_id'),
            'client_secret' => (string) config('services.passport.password_client_secret'),
            'scope' => '',
        ]);

        if ($oauth['status'] !== 200 || ! isset($oauth['body']['access_token'])) {
            return $this->validationError([
                'refresh_token' => [
                    'The refresh token is invalid or has expired.',
                ],
            ], 'Refresh failed.');
        }

        $body = $oauth['body'];

        return $this->ok([
            'token' => $body['access_token'],
            'refresh_token' => $body['refresh_token'] ?? $validated['refresh_token'],
            'expires_in' => $body['expires_in'] ?? null,
            'token_type' => $body['token_type'] ?? 'Bearer',
        ], 'Token refreshed.');
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->token()?->revoke();

        return $this->ok([
            'message' => 'Logged out successfully.',
        ], 'Logout successful.');
    }

    public function me(Request $request): JsonResponse
    {
        return $this->ok($request->user(), 'Authenticated user profile.');
    }

    public function verifyEmail(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'token' => ['required', 'string'],
        ]);

        return $this->completeEmailVerification($validated['token']);
    }

    public function verifyEmailLink(Request $request)
    {
        $validated = $request->validate([
            'token' => ['required', 'string'],
        ]);

        $result = $this->completeEmailVerification($validated['token']);

        if ($result->getStatusCode() !== 200) {
            return response(
                '<h2>Email verification failed</h2><p>Token is invalid or expired.</p>',
                400
            )->header('Content-Type', 'text/html');
        }

        return response(
            '<h2>Email verified successfully</h2><p>You can now return to the app and continue.</p>',
            200
        )->header('Content-Type', 'text/html');
    }

    public function verifyPhoneOtp(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'phone' => ['required', 'regex:/^(\+2519\d{8}|09\d{8})$/'],
            'otp' => ['required', 'digits:6'],
        ]);

        $user = User::query()
            ->where('phone', $validated['phone'])
            ->where('phone_otp', $validated['otp'])
            ->where('phone_otp_expires_at', '>=', now())
            ->first();

        if (! $user) {
            return $this->badRequest('Invalid or expired phone OTP.', [
                'otp' => ['OTP is invalid or expired.'],
            ]);
        }

        $user->phone_verified_at = now();
        $user->phone_otp = null;
        $user->phone_otp_expires_at = null;
        $user->save();

        return $this->ok($user, 'Phone verified successfully.');
    }

    public function resendConfirmation(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'confirmation_type' => ['required', Rule::in(['email', 'phone'])],
            'email' => ['nullable', 'email'],
            'phone' => ['nullable', 'regex:/^(\+2519\d{8}|09\d{8})$/'],
        ]);

        $user = null;
        if ($validated['confirmation_type'] === 'email' && !empty($validated['email'])) {
            $user = User::query()->where('email', $validated['email'])->first();
        }

        if ($validated['confirmation_type'] === 'phone' && !empty($validated['phone'])) {
            $user = User::query()->where('phone', $validated['phone'])->first();
        }

        if (! $user) {
            return $this->badRequest('User not found for confirmation resend.', [
                'user' => ['No matching user found.'],
            ]);
        }

        if ($validated['confirmation_type'] === 'email') {
            $token = Str::uuid()->toString();
            $expiresAt = now()->addMinutes(15);
            $user->email_verification_token = $token;
            $user->email_verification_expires_at = $expiresAt;
            $user->save();
            $this->sendEmailConfirmation($user, $token, $expiresAt);
            return $this->ok(null, 'Email confirmation resent.');
        }

        $otp = (string) random_int(100000, 999999);
        $otpExpiresAt = now()->addMinutes(3);
        $user->phone_otp = $otp;
        $user->phone_otp_expires_at = $otpExpiresAt;
        $user->save();
        $this->sendPhoneOtp($user, $otp, $otpExpiresAt);

        return $this->ok(null, 'Phone OTP resent.');
    }

    public function updateProfile(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        $validated = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => [
                'required',
                'string',
                'email',
                'max:255',
                Rule::unique('users', 'email')->ignore($user->id),
            ],
        ]);

        $user->fill($validated);
        $user->save();

        return $this->ok($user, 'Profile updated successfully.');
    }

    public function changePassword(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        $validator = Validator::make($request->all(), [
            'current_password' => ['required', 'string'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ]);

        if ($validator->fails()) {
            return $this->validationError($validator->errors()->toArray());
        }

        $validated = $validator->validated();

        if (! Hash::check($validated['current_password'], $user->password)) {
            return $this->validationError([
                'current_password' => [
                    'The current password is incorrect.',
                ],
            ]);
        }

        if (Hash::check($validated['password'], $user->password)) {
            return $this->badRequest(
                'New password must be different from your current password.',
                [
                    'password' => [
                        'Choose a password that is different from your current one.',
                    ],
                ],
            );
        }

        $user->password = $validated['password'];
        $user->save();

        return $this->ok(null, 'Password updated successfully.');
    }

    private function throttleKey(string $email, ?string $ip): string
    {
        return strtolower($email).'|'.($ip ?? 'unknown');
    }

    private function sendEmailConfirmation(User $user, string $token, \Carbon\CarbonInterface $expiresAt): void
    {
        $verificationLink = url('/api/auth/verify-email-link').'?token='.urlencode($token);
        $message = "Hello {$user->name},\n\n".
            "Click this link to verify your email: {$verificationLink}\n".
            "It expires at {$expiresAt->toDateTimeString()} (15 minutes).\n\n".
            "If you did not request this, ignore this message.";

        Mail::raw($message, static function ($mail) use ($user): void {
            $mail->to($user->email)->subject('Genbo Email Verification');
        });
    }

    private function sendPhoneOtp(User $user, string $otp, \Carbon\CarbonInterface $expiresAt): void
    {
        $message = "Your Genbo verification code is {$otp}. ".
            "It expires at {$expiresAt->toDateTimeString()}.";

        $this->smsSender->send((string) $user->phone, $message);
    }

    private function completeEmailVerification(string $token): JsonResponse
    {
        $user = User::query()
            ->where('email_verification_token', $token)
            ->where('email_verification_expires_at', '>=', now())
            ->first();

        if (! $user) {
            return $this->badRequest('Invalid or expired email verification token.', [
                'token' => ['Verification token is invalid or expired.'],
            ]);
        }

        $user->email_verified_at = now();
        $user->email_verification_token = null;
        $user->email_verification_expires_at = null;
        $user->save();

        return $this->ok($user, 'Email verified successfully.');
    }

    /**
     * @return array{status:int, body:array<string, mixed>}
     */
    private static function dispatchOAuthTokenRequest(array $formParams): array
    {
        $request = Request::create('/oauth/token', 'POST', $formParams, server: [
            'CONTENT_TYPE' => 'application/x-www-form-urlencoded',
            'HTTP_ACCEPT' => 'application/json',
        ]);
        /** @var Kernel $kernel */
        $kernel = app(Kernel::class);
        $response = $kernel->handle($request);
        $decoded = json_decode($response->getContent(), true);
        $kernel->terminate($request, $response);

        return [
            'status' => $response->getStatusCode(),
            'body' => is_array($decoded) ? $decoded : [],
        ];
    }

    private function passwordGrantConfigured(): bool
    {
        $id = config('services.passport.password_client_id');
        $secret = config('services.passport.password_client_secret');

        return is_string($id) && $id !== ''
            && is_string($secret) && $secret !== '';
    }
}
