<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

final class DeliveryAddress extends Model
{
    /**
     * @var list<string>
     */
    protected $fillable = [
        'user_id',
        'label',
        'address_line',
        'city',
        'phone',
        'latitude',
        'longitude',
        'is_default',
        'created_device_info',
        'updated_device_info',
    ];

    /**
     * @var array<string, string>
     */
    protected $casts = [
        'is_default' => 'boolean',
        'is_deleted' => 'boolean',
        'deleted_at' => 'datetime',
        'latitude' => 'float',
        'longitude' => 'float',
        'created_device_info' => 'array',
        'updated_device_info' => 'array',
        'deleted_device_info' => 'array',
    ];

    /**
     * @return BelongsTo<User, DeliveryAddress>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
