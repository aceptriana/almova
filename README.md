# ALMOVA — Ride Beyond

Aplikasi mobilitas digital (ride-hailing eksekutif) oleh **PT Alfatih Meridian Group**, terdiri dari aplikasi mobile **Flutter** (Customer & Driver) serta **Laravel REST API & Admin Panel** dengan database **MySQL**.

---

## 📁 Struktur Project

```text
almova/
├── lib/                        # Aplikasi Mobile Flutter (MVVM)
│   ├── data/
│   │   ├── repositories/       # AlmovaRepository (API + fallback)
│   │   └── services/           # AlmovaApiService (HTTP client)
│   ├── domain/
│   │   └── models/             # Model User, Service, Trip, Wallet, Notification
│   └── ui/
│       ├── core/               # Tema, logo, widget peta Jakarta
│       └── features/           # Auth, Customer, Driver, History, Profile, Shell
├── backend/                    # Laravel 13 REST API & Admin Dashboard
│   ├── app/Http/Controllers/
│   │   ├── Api/                # Auth, Service, Trip, Wallet, Notification
│   │   └── Admin/              # Dashboard, Trip, Driver, Customer, Transaction, Promo, Setting
│   ├── database/
│   │   ├── migrations/         # Skema tabel MySQL
│   │   └── seeders/            # Data awal akun, layanan, riwayat, transaksi
│   ├── resources/views/admin/  # Blade template Admin Panel (Tailwind + Chart.js)
│   └── routes/                 # api.php & web.php
├── pubspec.yaml                # Dependensi Flutter
└── README.md
```

---

## 📱 Fitur Aplikasi Mobile (Flutter)

- **Dual Role (Customer & Driver)** dalam satu aplikasi.
- **Layanan Armada**:
  - **ALMOVA Regular** (`Rp 68.000`) — Toyota Raize / Honda WR-V
  - **ALMOVA Premium** (`Rp 125.000`) — Toyota Camry / Alphard Executive
  - **ALMOVA Electric** (`Rp 85.000`) — Hyundai IONIQ 5 / BYD Seal EV
- **Peta & Lokasi**:
  - Integrasi OpenStreetMap (`flutter_map` + Nominatim reverse geocoding).
  - Izin lokasi GPS & notifikasi perangkat.
  - Pencarian driver dengan animasi, detail nama driver, model mobil, dan plat nomor.
  - Live tracking posisi driver menuju titik jemput.
- **Metode Pembayaran**:
  - **ALMOVA Pay** (dompet digital dengan riwayat mutasi)
  - **QRIS Instan**
  - **Tunai (Cash)**
- **Riwayat Perjalanan**:
  - Bukti perjalanan lengkap dengan nama driver, plat nomor, kategori layanan, rating, dan total biaya.

---

## 🌐 Backend REST API & Admin Panel (Laravel)

- **Framework**: Laravel 13 (PHP 8.4)
- **Database**: MySQL (Laragon)
- **Keamanan API**:
  - Bearer Token Authentication (`AuthenticateWithApiToken`)
  - Rate Limiting / Anti Brute-Force (`throttle:10,1` untuk login/register)
  - Database Transaction & Pessimistic Locking (`lockForUpdate()`) untuk mencegah *double spending* saldo
  - Validasi kepemilikan data (Anti-IDOR) dan sanitasi input
- **Admin Dashboard** (`/admin/dashboard`):
  - Statistik perjalanan, pendapatan, driver online, pelanggan, grafik Chart.js, dan peta operasional
  - CRUD Mitra Driver, Manajemen Perjalanan, Data Pelanggan, Transaksi Dompet, Promo & Voucher, serta Pengaturan Sistem.

---

## 🚀 Cara Menjalankan

### 1. Backend Laravel (`backend/`)

Pastikan MySQL (Laragon) aktif dengan database `almova`.

```powershell
cd C:\ACEP\almova\backend

# Jalankan migrasi & seeder (jika belum)
php -c php.ini artisan migrate --seed

# Jalankan server lokal
php -c php.ini artisan serve --port=8000 --host=0.0.0.0
```

- **Admin Panel**: `http://localhost:8000/admin/dashboard`
- **API Base URL**: `http://localhost:8000/api` (atau melalui Cloudflared Tunnel: `https://demo.alfatihmeridian.com/api`)

### 2. Aplikasi Mobile Flutter

```powershell
cd C:\ACEP\almova
flutter pub get
flutter run
```

---

## 🔑 Akun Demo Default

| Peran | Email | Password | Keterangan |
| :--- | :--- | :--- | :--- |
| **Customer** | `customer@almova.id` | `password123` | Saldo ALMOVA Pay: Rp 450.000 |
| **Driver** | `driver@almova.id` | `password123` | Toyota Camry Executive (`B 1829 ALV`) |

---

## 📡 Dokumentasi API Singkat

Detail lengkap endpoint API tersedia di [`backend/README.md`](backend/README.md).
