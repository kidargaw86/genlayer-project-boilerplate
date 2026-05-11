<?php

namespace App\Exceptions;

use Illuminate\Database\QueryException;
use Illuminate\Foundation\Exceptions\Handler as ExceptionHandler;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Throwable;

class Handler extends ExceptionHandler
{
    /**
     * The list of the inputs that are never flashed to the session on validation exceptions.
     *
     * @var array<int, string>
     */
    protected $dontFlash = [
        'current_password',
        'password',
        'password_confirmation',
    ];

    /**
     * Register the exception handling callbacks for the application.
     */
    public function register(): void
    {
        $this->reportable(function (Throwable $e) {
            //
        });

        $this->renderable(function (QueryException $e, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            $message = config('app.debug')
                ? $e->getMessage()
                : 'A database error occurred.';

            return response()->json([
                'success' => false,
                'message' => $message,
                'data' => null,
                'errors' => null,
                'meta' => [
                    'timestamp' => now()->toIso8601String(),
                    'api_version' => (string) config('app.api_version', 'v1'),
                ],
            ], 500);
        });
    }

    /**
     * Convert a validation exception to a standardized API JSON response.
     */
    protected function invalidJson($request, ValidationException $exception): JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => $exception->getMessage(),
            'data' => null,
            'errors' => $exception->errors(),
            'meta' => [
                'timestamp' => now()->toIso8601String(),
                'api_version' => (string) config('app.api_version', 'v1'),
            ],
        ], $exception->status);
    }
}
