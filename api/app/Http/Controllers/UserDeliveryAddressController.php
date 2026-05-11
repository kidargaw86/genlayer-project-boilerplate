<?php

declare(strict_types=1);

namespace App\Http\Controllers;

use App\Models\DeliveryAddress;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

final class UserDeliveryAddressController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $rows = $request->user()
            ->activeDeliveryAddresses()
            ->orderByDesc('is_default')
            ->orderByDesc('id')
            ->get();

        return $this->ok(
            $rows
                ->map(static fn (DeliveryAddress $a) => self::serialize($a))
                ->values()
                ->all(),
            'Delivery addresses retrieved.',
        );
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'label' => ['required', 'string', 'max:120'],
            'address_line' => ['required', 'string', 'max:255'],
            'city' => ['nullable', 'string', 'max:120'],
            'phone' => ['nullable', 'string', 'max:32'],
            'latitude' => [
                'nullable',
                'required_with:longitude',
                'numeric',
                'between:-90,90',
            ],
            'longitude' => [
                'nullable',
                'required_with:latitude',
                'numeric',
                'between:-180,180',
            ],
            'is_default' => ['sometimes', 'boolean'],
            'device_info' => ['nullable', 'array'],
        ]);

        $user = $request->user();
        $device = self::normalizeDeviceInfo($request);
        $makeDefault = $request->boolean('is_default');

        $address = DB::transaction(function () use (
            $user,
            $validated,
            $makeDefault,
            $device
        ): DeliveryAddress {
            $activeCount = $user->activeDeliveryAddresses()
                ->lockForUpdate()
                ->count();
            $effectiveDefault = $makeDefault || $activeCount === 0;

            if ($effectiveDefault) {
                $user->activeDeliveryAddresses()->update(['is_default' => false]);
            }

            return $user->deliveryAddresses()->create([
                'label' => $validated['label'],
                'address_line' => $validated['address_line'],
                'city' => $validated['city'] ?? null,
                'phone' => $validated['phone'] ?? null,
                'latitude' => $validated['latitude'] ?? null,
                'longitude' => $validated['longitude'] ?? null,
                'is_default' => $effectiveDefault,
                'created_device_info' => $device,
            ]);
        });

        return $this->created(
            self::serialize($address->fresh()),
            'Delivery address created.',
        );
    }

    public function update(
        Request $request,
        DeliveryAddress $deliveryAddress,
    ): JsonResponse {
        $validated = $request->validate([
            'label' => ['required', 'string', 'max:120'],
            'address_line' => ['required', 'string', 'max:255'],
            'city' => ['nullable', 'string', 'max:120'],
            'phone' => ['nullable', 'string', 'max:32'],
            'latitude' => [
                'nullable',
                'required_with:longitude',
                'numeric',
                'between:-90,90',
            ],
            'longitude' => [
                'nullable',
                'required_with:latitude',
                'numeric',
                'between:-180,180',
            ],
            'is_default' => ['sometimes', 'boolean'],
            'device_info' => ['nullable', 'array'],
        ]);

        $user = $request->user();
        $device = self::normalizeDeviceInfo($request);
        $newDefault = $deliveryAddress->is_default;
        if ($request->has('is_default')) {
            $newDefault = $request->boolean('is_default');
        }

        DB::transaction(function () use (
            $user,
            $deliveryAddress,
            $validated,
            $newDefault,
            $device
        ): void {
            if ($newDefault) {
                $user->activeDeliveryAddresses()
                    ->whereKeyNot($deliveryAddress->id)
                    ->update(['is_default' => false]);
            }

            $deliveryAddress->fill([
                'label' => $validated['label'],
                'address_line' => $validated['address_line'],
                'city' => $validated['city'] ?? null,
                'phone' => $validated['phone'] ?? null,
                'latitude' => $validated['latitude'] ?? null,
                'longitude' => $validated['longitude'] ?? null,
                'is_default' => $newDefault,
                'updated_device_info' => $device,
            ]);
            $deliveryAddress->save();

            if (
                $user->activeDeliveryAddresses()->exists()
                && ! $user->activeDeliveryAddresses()
                    ->where('is_default', true)
                    ->exists()
            ) {
                $deliveryAddress->is_default = true;
                $deliveryAddress->save();
            }
        });

        return $this->ok(
            self::serialize($deliveryAddress->fresh()),
            'Delivery address updated.',
        );
    }

    public function destroy(
        Request $request,
        DeliveryAddress $deliveryAddress,
    ): JsonResponse {
        $validated = $request->validate([
            'delete_reason' => ['required', 'string', 'max:500'],
            'device_info' => ['nullable', 'array'],
        ]);

        $user = $request->user();
        $device = self::normalizeDeviceInfo($request);

        DB::transaction(function () use (
            $user,
            $deliveryAddress,
            $validated,
            $device
        ): void {
            $wasDefault = $deliveryAddress->is_default;

            $deliveryAddress->is_deleted = true;
            $deliveryAddress->deleted_at = now();
            $deliveryAddress->delete_reason = $validated['delete_reason'];
            $deliveryAddress->deleted_device_info = $device;
            $deliveryAddress->is_default = false;
            $deliveryAddress->save();

            if ($wasDefault) {
                self::promoteDefaultIfMissing($user);
            }
        });

        return $this->ok(null, 'Delivery address removed.');
    }

    /**
     * @return array<string, mixed>
     */
    private static function serialize(DeliveryAddress $a): array
    {
        return [
            'id' => $a->id,
            'label' => $a->label,
            'address_line' => $a->address_line,
            'city' => $a->city,
            'phone' => $a->phone,
            'latitude' => $a->latitude,
            'longitude' => $a->longitude,
            'is_default' => $a->is_default,
            'created_at' => $a->created_at?->toIso8601String(),
            'updated_at' => $a->updated_at?->toIso8601String(),
        ];
    }

    /**
     * @return array<string, string|int|float|bool>|null
     */
    private static function normalizeDeviceInfo(Request $request): ?array
    {
        $raw = $request->input('device_info');
        if (! is_array($raw)) {
            return null;
        }

        $clean = [];
        foreach ($raw as $key => $value) {
            if (count($clean) >= 40) {
                break;
            }
            if (! is_string($key) || strlen($key) > 64) {
                continue;
            }
            if (
                is_scalar($value)
                && (! is_string($value) || strlen($value) <= 500)
            ) {
                $clean[$key] = $value;
            }
        }

        return $clean === [] ? null : $clean;
    }

    private static function promoteDefaultIfMissing(User $user): void
    {
        if ($user->activeDeliveryAddresses()->where('is_default', true)->exists()) {
            return;
        }

        $next = $user->activeDeliveryAddresses()->orderBy('id')->first();
        if ($next !== null) {
            $next->is_default = true;
            $next->save();
        }
    }
}
