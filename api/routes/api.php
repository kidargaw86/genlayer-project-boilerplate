<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\HealthController;
use App\Http\Controllers\UserDeliveryAddressController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

Route::get('/health', HealthController::class);

Route::post('/auth/register', [AuthController::class, 'register']);
Route::post('/auth/login', [AuthController::class, 'login']);
Route::post('/auth/verify-email', [AuthController::class, 'verifyEmail']);
Route::get('/auth/verify-email-link', [AuthController::class, 'verifyEmailLink']);
Route::post('/auth/verify-phone', [AuthController::class, 'verifyPhoneOtp']);
Route::post('/auth/resend-confirmation', [AuthController::class, 'resendConfirmation']);
Route::post('/auth/refresh', [AuthController::class, 'refresh']);

Route::middleware('auth:api')->group(function () {
    Route::post('/auth/logout', [AuthController::class, 'logout']);
    Route::get('/auth/me', [AuthController::class, 'me']);
    Route::put('/auth/profile', [AuthController::class, 'updateProfile']);
    Route::put('/auth/password', [AuthController::class, 'changePassword']);

    Route::get('/user/delivery-addresses', [
        UserDeliveryAddressController::class,
        'index',
    ]);
    Route::post('/user/delivery-addresses', [
        UserDeliveryAddressController::class,
        'store',
    ]);
    Route::put('/user/delivery-addresses/{deliveryAddress}', [
        UserDeliveryAddressController::class,
        'update',
    ]);
    Route::delete('/user/delivery-addresses/{deliveryAddress}', [
        UserDeliveryAddressController::class,
        'destroy',
    ]);

    Route::get('/user', function (Request $request) {
        return $request->user();
    });
});
