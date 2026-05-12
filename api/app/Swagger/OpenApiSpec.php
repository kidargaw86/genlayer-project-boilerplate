<?php

namespace App\Swagger;

/**
 * @OA\Info(
 *     title="Genbo API",
 *     version="1.0.0",
 *     description="Genbo backend API with Passport authentication"
 * )
 *
 * @OA\Server(
 *     url=L5_SWAGGER_CONST_HOST,
 *     description="Genbo API Server"
 * )
 *
 * @OA\SecurityScheme(
 *     securityScheme="bearerAuth",
 *     type="http",
 *     scheme="bearer",
 *     bearerFormat="JWT"
 * )
 *
 * @OA\Tag(
 *     name="Health",
 *     description="Health and system status endpoints"
 * )
 *
 * @OA\Tag(
 *     name="Auth",
 *     description="Authentication endpoints"
 * )
 *
 * @OA\Schema(
 *     schema="HealthResponse",
 *     type="object",
 *     @OA\Property(property="status", type="string", example="ok"),
 *     @OA\Property(property="service", type="string", example="laravel-api"),
 *     @OA\Property(property="timestamp", type="string", format="date-time")
 * )
 *
 * @OA\Schema(
 *     schema="AuthSuccessResponse",
 *     type="object",
 *     @OA\Property(property="token", type="string"),
 *     @OA\Property(property="token_type", type="string", example="Bearer"),
 *     @OA\Property(
 *         property="user",
 *         type="object",
 *         @OA\Property(property="id", type="integer", example=1),
 *         @OA\Property(property="name", type="string", example="Jane Doe"),
 *         @OA\Property(property="email", type="string", example="jane@example.com")
 *     )
 * )
 *
 * @OA\Schema(
 *     schema="ValidationErrorResponse",
 *     type="object",
 *     @OA\Property(property="message", type="string", example="The given data was invalid."),
 *     @OA\Property(
 *         property="errors",
 *         type="object",
 *         additionalProperties=@OA\Schema(
 *             type="array",
 *             @OA\Items(type="string")
 *         )
 *     )
 * )
 *
 * @OA\Schema(
 *     schema="UnauthorizedResponse",
 *     type="object",
 *     @OA\Property(property="message", type="string", example="Unauthenticated.")
 * )
 *
 * @OA\Get(
 *     path="/api/health",
 *     tags={"Health"},
 *     summary="Health check",
 *     @OA\Response(
 *         response=200,
 *         description="Service health",
 *         @OA\JsonContent(ref="#/components/schemas/HealthResponse")
 *     )
 * )
 *
 * @OA\Post(
 *     path="/api/auth/register",
 *     tags={"Auth"},
 *     summary="Register new user",
 *     @OA\RequestBody(
 *         required=true,
 *         @OA\JsonContent(
 *             required={"name","email","confirm_email","phone","role","confirmation_type","accepted_terms","password","password_confirmation"},
 *             @OA\Property(property="name", type="string", example="Jane Doe"),
 *             @OA\Property(property="email", type="string", example="jane@example.com"),
 *             @OA\Property(property="confirm_email", type="string", example="jane@example.com"),
 *             @OA\Property(property="phone", type="string", example="0912345678"),
 *             @OA\Property(property="role", type="string", enum={"client","driver","distributor"}, example="client"),
 *             @OA\Property(property="client_type", type="string", enum={"shop","individual"}, nullable=true, example="shop"),
 *             @OA\Property(property="confirmation_type", type="string", enum={"email","phone"}, example="email"),
 *             @OA\Property(property="accepted_terms", type="boolean", example=true),
 *             @OA\Property(property="password", type="string", example="password123"),
 *             @OA\Property(property="password_confirmation", type="string", example="password123")
 *         )
 *     ),
 *     @OA\Response(
 *         response=201,
 *         description="User registered",
 *         @OA\JsonContent(ref="#/components/schemas/AuthSuccessResponse")
 *     ),
 *     @OA\Response(
 *         response=422,
 *         description="Validation error",
 *         @OA\JsonContent(ref="#/components/schemas/ValidationErrorResponse")
 *     ),
 *     @OA\Response(
 *         response=409,
 *         description="Already registered but pending confirmation",
 *         @OA\JsonContent(
 *             type="object",
 *             @OA\Property(property="success", type="boolean", example=false),
 *             @OA\Property(property="message", type="string", example="This email is already registered but not yet verified."),
 *             @OA\Property(
 *                 property="data",
 *                 type="object",
 *                 @OA\Property(property="confirmation_type", type="string", example="email"),
 *                 @OA\Property(property="email", type="string", example="jane@example.com"),
 *                 @OA\Property(property="phone", type="string", example="0912345678"),
 *                 @OA\Property(property="resend_endpoint", type="string", example="/api/auth/resend-confirmation")
 *             )
 *         )
 *     )
 * )
 *
 * @OA\Post(
 *     path="/api/auth/verify-email",
 *     tags={"Auth"},
 *     summary="Verify email with token",
 *     @OA\RequestBody(
 *         required=true,
 *         @OA\JsonContent(
 *             required={"token"},
 *             @OA\Property(property="token", type="string", example="uuid-token")
 *         )
 *     ),
 *     @OA\Response(response=200, description="Email verified"),
 *     @OA\Response(
 *         response=400,
 *         description="Invalid or expired token",
 *         @OA\JsonContent(ref="#/components/schemas/ValidationErrorResponse")
 *     )
 * )
 *
 * @OA\Get(
 *     path="/api/auth/verify-email-link",
 *     tags={"Auth"},
 *     summary="Verify email by clickable link token",
 *     @OA\Parameter(
 *         name="token",
 *         in="query",
 *         required=true,
 *         @OA\Schema(type="string")
 *     ),
 *     @OA\Response(response=200, description="HTML success page"),
 *     @OA\Response(response=400, description="HTML error page")
 * )
 *
 * @OA\Post(
 *     path="/api/auth/verify-phone",
 *     tags={"Auth"},
 *     summary="Verify phone with OTP",
 *     @OA\RequestBody(
 *         required=true,
 *         @OA\JsonContent(
 *             required={"phone","otp"},
 *             @OA\Property(property="phone", type="string", example="0912345678"),
 *             @OA\Property(property="otp", type="string", example="123456")
 *         )
 *     ),
 *     @OA\Response(response=200, description="Phone verified"),
 *     @OA\Response(
 *         response=400,
 *         description="Invalid or expired OTP",
 *         @OA\JsonContent(ref="#/components/schemas/ValidationErrorResponse")
 *     )
 * )
 *
 * @OA\Post(
 *     path="/api/auth/resend-confirmation",
 *     tags={"Auth"},
 *     summary="Resend email token or phone OTP",
 *     @OA\RequestBody(
 *         required=true,
 *         @OA\JsonContent(
 *             required={"confirmation_type"},
 *             @OA\Property(property="confirmation_type", type="string", enum={"email","phone"}, example="email"),
 *             @OA\Property(property="email", type="string", nullable=true, example="jane@example.com"),
 *             @OA\Property(property="phone", type="string", nullable=true, example="0912345678")
 *         )
 *     ),
 *     @OA\Response(response=200, description="Confirmation resent"),
 *     @OA\Response(
 *         response=400,
 *         description="User not found or bad request",
 *         @OA\JsonContent(ref="#/components/schemas/ValidationErrorResponse")
 *     )
 * )
 *
 * @OA\Post(
 *     path="/api/auth/login",
 *     tags={"Auth"},
 *     summary="Login user",
 *     @OA\RequestBody(
 *         required=true,
 *         @OA\JsonContent(
 *             required={"email","password"},
 *             @OA\Property(property="email", type="string", example="jane@example.com"),
 *             @OA\Property(property="password", type="string", example="password123")
 *         )
 *     ),
 *     @OA\Response(
 *         response=200,
 *         description="Authenticated",
 *         @OA\JsonContent(ref="#/components/schemas/AuthSuccessResponse")
 *     ),
 *     @OA\Response(
 *         response=422,
 *         description="Validation error",
 *         @OA\JsonContent(ref="#/components/schemas/ValidationErrorResponse")
 *     )
 * )
 *
 * @OA\Post(
 *     path="/api/auth/refresh",
 *     tags={"Auth"},
 *     summary="Refresh access token (requires Passport password client on server)",
 *     @OA\RequestBody(
 *         required=true,
 *         @OA\JsonContent(
 *             required={"refresh_token"},
 *             @OA\Property(property="refresh_token", type="string")
 *         )
 *     ),
 *     @OA\Response(
 *         response=200,
 *         description="Standard envelope; success true with new token in data",
 *         @OA\JsonContent(
 *             type="object",
 *             @OA\Property(property="success", type="boolean"),
 *             @OA\Property(property="message", type="string"),
 *             @OA\Property(property="data", type="object")
 *         )
 *     )
 * )
 *
 * @OA\Get(
 *     path="/api/auth/me",
 *     tags={"Auth"},
 *     summary="Get authenticated user profile",
 *     security={{"bearerAuth":{}}},
 *     @OA\Response(response=200, description="Current user"),
 *     @OA\Response(
 *         response=401,
 *         description="Unauthorized",
 *         @OA\JsonContent(ref="#/components/schemas/UnauthorizedResponse")
 *     )
 * )
 *
 * @OA\Put(
 *     path="/api/auth/password",
 *     tags={"Auth"},
 *     summary="Change password (authenticated user only)",
 *     security={{"bearerAuth":{}}},
 *     @OA\RequestBody(
 *         required=true,
 *         @OA\JsonContent(
 *             required={"current_password","password","password_confirmation"},
 *             @OA\Property(property="current_password", type="string", example="password"),
 *             @OA\Property(property="password", type="string", example="newpassword123"),
 *             @OA\Property(property="password_confirmation", type="string", example="newpassword123")
 *         )
 *     ),
 *     @OA\Response(
 *         response=200,
 *         description="Always HTTP 200. Check success: true for update, false for validation or business rules (errors populated).",
 *         @OA\JsonContent(
 *             type="object",
 *             @OA\Property(property="success", type="boolean"),
 *             @OA\Property(property="message", type="string"),
 *             @OA\Property(property="data", nullable=true),
 *             @OA\Property(property="errors", nullable=true, type="object")
 *         )
 *     ),
 *     @OA\Response(
 *         response=401,
 *         description="Missing or invalid bearer token",
 *         @OA\JsonContent(ref="#/components/schemas/UnauthorizedResponse")
 *     )
 * )
 *
 * @OA\Post(
 *     path="/api/auth/logout",
 *     tags={"Auth"},
 *     summary="Logout current token",
 *     security={{"bearerAuth":{}}},
 *     @OA\Response(
 *         response=200,
 *         description="Logged out",
 *         @OA\JsonContent(
 *             type="object",
 *             @OA\Property(property="message", type="string", example="Logged out successfully.")
 *         )
 *     ),
 *     @OA\Response(
 *         response=401,
 *         description="Unauthorized",
 *         @OA\JsonContent(ref="#/components/schemas/UnauthorizedResponse")
 *     )
 * )
 */
class OpenApiSpec
{
}
