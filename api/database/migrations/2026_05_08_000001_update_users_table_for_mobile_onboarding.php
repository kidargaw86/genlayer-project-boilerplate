<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasColumn('users', 'phone')) {
            Schema::table('users', function (Blueprint $table): void {
                $table->string('phone')->nullable()->after('email');
            });
        }

        if (! Schema::hasColumn('users', 'phone_otp')) {
            Schema::table('users', function (Blueprint $table): void {
                $table->string('phone_otp', 6)->nullable()->after('phone');
                $table->timestamp('phone_otp_expires_at')->nullable()->after('phone_otp');
                $table->timestamp('phone_verified_at')->nullable()->after('phone_otp_expires_at');
            });
        }

        if (! Schema::hasColumn('users', 'is_active')) {
            Schema::table('users', function (Blueprint $table): void {
                $table->boolean('is_active')->default(true)->after('password');
                $table->string('role')->default('client')->after('is_active');
                $table->string('client_type')->nullable()->after('role');
                $table->string('confirmation_type')->default('email')->after('client_type');
            });
        }

        if (! Schema::hasColumn('users', 'email_verification_token')) {
            Schema::table('users', function (Blueprint $table): void {
                $table->string('email_verification_token')->nullable()->after('email_verified_at');
                $table->timestamp('email_verification_expires_at')->nullable()->after('email_verification_token');
            });
        }

        if (Schema::hasColumn('users', 'remember_token')) {
            Schema::table('users', function (Blueprint $table): void {
                $table->dropRememberToken();
            });
        }
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            if (! Schema::hasColumn('users', 'remember_token')) {
                $table->rememberToken();
            }
        });
    }
};
