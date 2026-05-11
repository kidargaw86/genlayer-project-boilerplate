<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('delivery_addresses', function (Blueprint $table): void {
            if (! Schema::hasColumn('delivery_addresses', 'is_deleted')) {
                $table->boolean('is_deleted')->default(false)->after('is_default');
                $table->index('is_deleted');
            }
            if (! Schema::hasColumn('delivery_addresses', 'deleted_at')) {
                $table->timestamp('deleted_at')->nullable()->after('is_deleted');
            }
            if (! Schema::hasColumn('delivery_addresses', 'delete_reason')) {
                $table->string('delete_reason', 500)->nullable()->after('deleted_at');
            }
            if (! Schema::hasColumn('delivery_addresses', 'created_device_info')) {
                $table->json('created_device_info')->nullable()->after('delete_reason');
            }
            if (! Schema::hasColumn('delivery_addresses', 'updated_device_info')) {
                $table->json('updated_device_info')->nullable()->after('created_device_info');
            }
            if (! Schema::hasColumn('delivery_addresses', 'deleted_device_info')) {
                $table->json('deleted_device_info')->nullable()->after('updated_device_info');
            }
        });
    }

    public function down(): void
    {
        Schema::table('delivery_addresses', function (Blueprint $table): void {
            $columns = [
                'deleted_device_info',
                'updated_device_info',
                'created_device_info',
                'delete_reason',
                'deleted_at',
                'is_deleted',
            ];
            foreach ($columns as $column) {
                if (Schema::hasColumn('delivery_addresses', $column)) {
                    $table->dropColumn($column);
                }
            }
        });
    }
};
