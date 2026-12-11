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
        // 1. Modifikasi/Perkaya tabel users
        Schema::table('users', function (Blueprint $table) {
            $table->string('phone')->nullable()->after('email');
            $table->string('role')->default('customer')->after('phone'); // customer, driver
            $table->string('vehicle_plate')->nullable()->after('role');
            $table->string('vehicle_model')->nullable()->after('vehicle_plate');
            $table->decimal('balance', 15, 2)->default(0)->after('vehicle_model');
            $table->boolean('is_online')->default(false)->after('balance');
            $table->string('api_token', 80)->unique()->nullable()->after('password');
        });

        // 2. Tabel Layanan Armada (Services)
        Schema::create('services', function (Blueprint $table) {
            $table->id();
            $table->string('slug')->unique(); // regular, premium, electric
            $table->string('name');
            $table->string('short_name');
            $table->string('badge');
            $table->string('vehicle_model');
            $table->text('description');
            $table->string('specs');
            $table->decimal('price', 12, 2);
            $table->string('eta');
            $table->string('seats');
            $table->boolean('is_electric')->default(false);
            $table->boolean('is_premium')->default(false);
            $table->timestamps();
        });

        // 3. Tabel Pesanan / Perjalanan (Trips)
        Schema::create('trips', function (Blueprint $table) {
            $table->id();
            $table->string('trip_code')->unique(); // ALV-8821
            $table->foreignId('customer_id')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignId('driver_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('driver_name')->default('Hendra Wijaya');
            $table->string('vehicle_plate')->default('B 1829 ALV');
            $table->string('vehicle_model')->default('Toyota Camry Executive');
            $table->string('service_name')->default('ALMOVA Regular');
            $table->string('fleet_type')->default('Armada Mitra');
            $table->string('pickup_address');
            $table->decimal('pickup_lat', 10, 7)->nullable();
            $table->decimal('pickup_lng', 10, 7)->nullable();
            $table->string('destination_address');
            $table->decimal('destination_lat', 10, 7)->nullable();
            $table->decimal('destination_lng', 10, 7)->nullable();
            $table->decimal('price', 12, 2);
            $table->string('payment_method')->default('ALMOVA Pay'); // ALMOVA Pay, QRIS Instan, Tunai (Cash)
            $table->string('payment_status')->default('paid'); // pending, paid
            $table->string('status')->default('Aktif'); // Aktif, Selesai, Dibatalkan
            $table->string('rating')->default('5.0');
            $table->string('date_label')->nullable();
            $table->timestamps();
        });

        // 4. Tabel Transaksi Dompet (Wallet Transactions)
        Schema::create('wallet_transactions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('label');
            $table->decimal('amount', 12, 2);
            $table->string('type'); // credit, debit
            $table->string('time_label');
            $table->timestamps();
        });

        // 5. Tabel Notifikasi
        Schema::create('app_notifications', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained('users')->cascadeOnDelete();
            $table->string('title');
            $table->text('description');
            $table->string('icon')->default('local_offer_rounded');
            $table->integer('target_tab_index')->default(0);
            $table->boolean('is_read')->default(false);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('app_notifications');
        Schema::dropIfExists('wallet_transactions');
        Schema::dropIfExists('trips');
        Schema::dropIfExists('services');

        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn([
                'phone',
                'role',
                'vehicle_plate',
                'vehicle_model',
                'balance',
                'is_online',
                'api_token',
            ]);
        });
    }
};
