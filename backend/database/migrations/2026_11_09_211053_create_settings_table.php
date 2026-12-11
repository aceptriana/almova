<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('app_settings', function (Blueprint $table) {
            $table->id();
            $table->string('app_name')->default('ALMOVA');
            $table->string('app_tagline')->default('Ride Beyond · Digital Mobility');
            $table->string('company_name')->default('PT Alfatih Meridian Group');
            $table->string('support_email')->default('support@almova.id');
            $table->string('support_phone')->default('081288990011');
            $table->decimal('driver_commission_percent', 5, 2)->default(15.00); // 15% untuk platform
            $table->boolean('maintenance_mode')->default(false);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('app_settings');
    }
};
