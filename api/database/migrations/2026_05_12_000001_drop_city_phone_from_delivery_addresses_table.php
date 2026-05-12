<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('delivery_addresses', function (Blueprint $table): void {
            if (Schema::hasColumn('delivery_addresses', 'city')) {
                $table->dropColumn('city');
            }
            if (Schema::hasColumn('delivery_addresses', 'phone')) {
                $table->dropColumn('phone');
            }
        });
    }

    public function down(): void
    {
        Schema::table('delivery_addresses', function (Blueprint $table): void {
            if (! Schema::hasColumn('delivery_addresses', 'city')) {
                $table->string('city', 120)->nullable()->after('address_line');
            }
            if (! Schema::hasColumn('delivery_addresses', 'phone')) {
                $table->string('phone', 32)->nullable()->after('city');
            }
        });
    }
};
