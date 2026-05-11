<?php

declare(strict_types=1);

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;

class HealthController extends Controller
{
    public function __invoke(): JsonResponse
    {
        return $this->ok([
            'status' => 'ok',
            'service' => 'laravel-api',
            'timestamp' => now()->toIso8601String(),
        ], 'Health check successful.');
    }
}
