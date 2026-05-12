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
     *
     * For /api/* JSON requests: always HTTP 200; clients use success, message,
     * and errors. Top-level message is the first field error when present.
     */
    protected function invalidJson($request, ValidationException $exception): JsonResponse
    {
        $errors = $exception->errors();
        $firstFieldMessage = collect($errors)->flatten()->first();
        $message = is_string($firstFieldMessage) && $firstFieldMessage !== ''
            ? $firstFieldMessage
            : $exception->getMessage();

        $payload = [
            'success' => false,
            'message' => $message,
            'data' => null,
            'errors' => $errors,
            'meta' => [
                'timestamp' => now()->toIso8601String(),
                'api_version' => (string) config('app.api_version', 'v1'),
            ],
        ];

        if ($request->is('api/*')) {
            return response()->json($payload, 200);
        }

        return response()->json($payload, $exception->status);
    }
}
