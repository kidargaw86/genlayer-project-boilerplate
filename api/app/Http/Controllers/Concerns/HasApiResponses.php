<?php

declare(strict_types=1);

namespace App\Http\Controllers\Concerns;

use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Http\JsonResponse;

trait HasApiResponses
{
    protected function ok(mixed $data = null, string $message = 'Request successful.'): JsonResponse
    {
        return $this->respond(true, $message, $data, null, 200);
    }

    protected function created(mixed $data = null, string $message = 'Resource created successfully.'): JsonResponse
    {
        return $this->respond(true, $message, $data, null, 201);
    }

    protected function badRequest(string $message = 'Bad request.', ?array $errors = null): JsonResponse
    {
        return $this->respond(false, $message, null, $errors, 400);
    }

    protected function validationError(array $errors, string $message = 'The given data was invalid.'): JsonResponse
    {
        $first = collect($errors)->flatten()->first();
        $resolvedMessage = is_string($first) && $first !== ''
            ? $first
            : $message;

        return $this->respond(false, $resolvedMessage, null, $errors, 422);
    }

    protected function serverError(string $message = 'Server error.'): JsonResponse
    {
        return $this->respond(false, $message, null, null, 500);
    }

    protected function respond(
        bool $success,
        string $message,
        mixed $data,
        ?array $errors,
        int $statusCode
    ): JsonResponse {
        $meta = [
            'timestamp' => now()->toIso8601String(),
            'api_version' => (string) config('app.api_version', 'v1'),
        ];

        if ($data instanceof LengthAwarePaginator) {
            $meta['pagination'] = [
                'current_page' => $data->currentPage(),
                'last_page' => $data->lastPage(),
                'per_page' => $data->perPage(),
                'total' => $data->total(),
                'from' => $data->firstItem(),
                'to' => $data->lastItem(),
                'has_more_pages' => $data->hasMorePages(),
            ];
            $data = $data->items();
        }

        $httpStatus = $statusCode;
        if (
            ! $success
            && $statusCode >= 400
            && $statusCode < 500
            && request()->is('api/*')
        ) {
            $httpStatus = 200;
        }

        return response()->json([
            'success' => $success,
            'message' => $message,
            'data' => $data,
            'errors' => $errors,
            'meta' => $meta,
        ], $httpStatus);
    }
}
