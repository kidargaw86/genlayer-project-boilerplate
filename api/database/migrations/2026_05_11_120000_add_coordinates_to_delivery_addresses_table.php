<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('delivery_addresses', function (Blueprint $table): void {
            if (! Schema::hasColumn('delivery_addresses', 'latitude')) {
                $table->decimal('latitude', 10, 7)->nullable()->after('address_line');
            }
            if (! Schema::hasColumn('delivery_addresses', 'longitude')) {
                $table->decimal('longitude', 10, 7)->nullable()->after('latitude');
            }
        });
    }

    public function down(): void
    {
        Schema::table('delivery_addresses', function (Blueprint $table): void {
            if (Schema::hasColumn('delivery_addresses', 'longitude')) {
                $table->dropColumn('longitude');
            }
            if (Schema::hasColumn('delivery_addresses', 'latitude')) {
                $table->dropColumn('latitude');
            }
        });
    }
};
