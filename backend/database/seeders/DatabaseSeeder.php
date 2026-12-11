<?php

namespace Database\Seeders;

use App\Models\AppNotification;
use App\Models\Service;
use App\Models\Trip;
use App\Models\User;
use App\Models\WalletTransaction;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // 1. Akun Default Customer & Driver
        $customer = User::updateOrCreate(
            ['email' => 'customer@almova.id'],
            [
                'name' => 'Aditya Pratama',
                'phone' => '081288990011',
                'password' => Hash::make('password123'),
                'role' => 'customer',
                'balance' => 450000,
                'api_token' => Str::random(60),
            ]
        );

        $driver = User::updateOrCreate(
            ['email' => 'driver@almova.id'],
            [
                'name' => 'Hendra Wijaya',
                'phone' => '081377889922',
                'password' => Hash::make('password123'),
                'role' => 'driver',
                'vehicle_plate' => 'B 1829 ALV',
                'vehicle_model' => 'Toyota Camry Executive · Hitam Metalik',
                'balance' => 1240000,
                'is_online' => true,
                'api_token' => Str::random(60),
            ]
        );

        // 2. Kategori Layanan ALMOVA
        $services = [
            [
                'slug' => 'regular',
                'name' => 'ALMOVA Regular',
                'short_name' => 'Regular',
                'badge' => 'Urban Daily',
                'vehicle_model' => 'Toyota Raize / Honda WR-V',
                'description' => 'Mobilitas harian yang efisien, aman, dan nyaman untuk kebutuhan transportasi umum urban.',
                'specs' => 'Standar kebersihan tinggi · AC dingin · Pengemudi terverifikasi',
                'price' => 68000,
                'eta' => '3 mnt',
                'seats' => '4 kursi',
                'is_electric' => false,
                'is_premium' => false,
            ],
            [
                'slug' => 'premium',
                'name' => 'ALMOVA Premium',
                'short_name' => 'Premium',
                'badge' => 'Executive Class',
                'vehicle_model' => 'Toyota Camry / Alphard Executive',
                'description' => 'Pengalaman perjalanan dengan standar kendaraan dan pelayanan lebih tinggi untuk eksekutif dan perjalanan bisnis.',
                'specs' => 'Kabin ekstra senyap · Air mineral & Wi-Fi · Chauffeur protokol bisnis',
                'price' => 125000,
                'eta' => '5 mnt',
                'seats' => '4 kursi VIP',
                'is_electric' => false,
                'is_premium' => true,
            ],
            [
                'slug' => 'electric',
                'name' => 'ALMOVA Electric',
                'short_name' => 'Electric',
                'badge' => 'Zero Emission EV',
                'vehicle_model' => 'Hyundai IONIQ 5 / BYD Seal EV',
                'description' => 'Perjalanan ramah lingkungan menggunakan kendaraan listrik (EV) modern dan bebas emisi.',
                'specs' => '100% Battery Electric Vehicle · Perjalanan halus tanpa getaran mesin',
                'price' => 85000,
                'eta' => '4 mnt',
                'seats' => '4 kursi Eco',
                'is_electric' => true,
                'is_premium' => false,
            ],
        ];

        foreach ($services as $svc) {
            Service::updateOrCreate(['slug' => $svc['slug']], $svc);
        }

        // 3. Riwayat Perjalanan Awal
        $trips = [
            [
                'trip_code' => 'ALV-8821',
                'customer_id' => $customer->id,
                'driver_id' => $driver->id,
                'driver_name' => 'Hendra Wijaya',
                'vehicle_plate' => 'B 1829 ALV',
                'vehicle_model' => 'Toyota Alphard Executive · Hitam Metalik',
                'service_name' => 'ALMOVA Premium',
                'fleet_type' => 'Armada Eksekutif',
                'pickup_address' => 'Menara Sudirman, SCBD Jakarta',
                'pickup_lat' => -6.2246,
                'pickup_lng' => 106.8096,
                'destination_address' => 'Pacific Place Mall, Senayan',
                'destination_lat' => -6.2254,
                'destination_lng' => 106.8012,
                'price' => 125000,
                'payment_method' => 'ALMOVA Pay',
                'status' => 'Selesai',
                'rating' => '5.0',
                'date_label' => 'Hari ini · 09.15',
            ],
            [
                'trip_code' => 'ALV-8790',
                'customer_id' => $customer->id,
                'driver_id' => $driver->id,
                'driver_name' => 'Rizky Pratama',
                'vehicle_plate' => 'B 2045 EVX',
                'vehicle_model' => 'Hyundai IONIQ 5 Signature · Midnight Black',
                'service_name' => 'ALMOVA Electric',
                'fleet_type' => 'Armada EV',
                'pickup_address' => 'Plaza Indonesia, Thamrin',
                'pickup_lat' => -6.1931,
                'pickup_lng' => 106.8220,
                'destination_address' => 'Kemang Village Residence',
                'destination_lat' => -6.2607,
                'destination_lng' => 106.8133,
                'price' => 85000,
                'payment_method' => 'QRIS Instan',
                'status' => 'Selesai',
                'rating' => '4.9',
                'date_label' => 'Kemarin · 18.20',
            ],
            [
                'trip_code' => 'ALV-8742',
                'customer_id' => $customer->id,
                'driver_id' => $driver->id,
                'driver_name' => 'Budi Santoso',
                'vehicle_plate' => 'B 1492 ALM',
                'vehicle_model' => 'Toyota Raize GR Sport · Obsidian Black',
                'service_name' => 'ALMOVA Regular',
                'fleet_type' => 'Armada Urban',
                'pickup_address' => 'Apartemen Senopati Suites',
                'pickup_lat' => -6.2329,
                'pickup_lng' => 106.8077,
                'destination_address' => 'Mega Kuningan Business District',
                'destination_lat' => -6.2297,
                'destination_lng' => 106.8266,
                'price' => 68000,
                'payment_method' => 'Tunai (Cash)',
                'status' => 'Selesai',
                'rating' => '5.0',
                'date_label' => '3 hari lalu · 08.05',
            ],
        ];

        foreach ($trips as $t) {
            Trip::updateOrCreate(['trip_code' => $t['trip_code']], $t);
        }

        // 4. Transaksi Dompet Customer & Driver
        WalletTransaction::updateOrCreate(
            ['label' => 'Perjalanan ALMOVA Premium (ALV-8821)'],
            [
                'user_id' => $customer->id,
                'amount' => -125000,
                'type' => 'debit',
                'time_label' => 'Hari ini · 09.15',
            ]
        );

        WalletTransaction::updateOrCreate(
            ['label' => 'Top Up ALMOVA Pay'],
            [
                'user_id' => $customer->id,
                'amount' => 500000,
                'type' => 'credit',
                'time_label' => 'Kemarin · 10.00',
            ]
        );

        WalletTransaction::updateOrCreate(
            ['label' => 'Pendapatan Bersih ALV-8821'],
            [
                'user_id' => $driver->id,
                'amount' => 100000,
                'type' => 'credit',
                'time_label' => 'Hari ini · 09.40',
            ]
        );

        // 5. Notifikasi Aplikasi
        $notifications = [
            [
                'title' => 'Voucher Retensi RIDEBEYOND (-20%)',
                'description' => 'Nikmati potongan hingga Rp20.000 untuk layanan Regular, Premium, atau Electric di Jakarta.',
                'icon' => 'local_offer_rounded',
                'target_tab_index' => 1,
            ],
            [
                'title' => 'Standar Keamanan & Verifikasi Mitra',
                'description' => 'Seluruh mitra pengemudi dan armada telah melalui proses seleksi dan verifikasi berlapis.',
                'icon' => 'verified_user_rounded',
                'target_tab_index' => 0,
            ],
            [
                'title' => 'Dompet Digital ALMOVA Pay Siap Digunakan',
                'description' => 'Nikmati kemudahan pembayaran nontunai yang transparan dan instan.',
                'icon' => 'account_balance_wallet_rounded',
                'target_tab_index' => 0,
            ],
        ];

        foreach ($notifications as $n) {
            AppNotification::updateOrCreate(['title' => $n['title']], $n);
        }
    }
}
