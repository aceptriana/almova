# ALMOVA REST API Documentation (Laravel)

Backend API untuk aplikasi transportasi eksekutif **ALMOVA**.

## 🚀 Panduan Menjalankan Server Backend

Pastikan Anda berada di direktori `C:\ACEP\almova\backend`:

```bash
cd C:\ACEP\almova\backend

# Jalankan server Laravel (port 8000)
php -c php.ini artisan serve --port=8000 --host=0.0.0.0
```

> **Base URL**:
> - Browser / Postman: `http://localhost:8000/api`
> - Android Emulator: `http://10.0.2.2:8000/api`
> - HP Fisik (Wifi Sama): `http://<IP_KOMPUTER_ANDA>:8000/api`

---

## 🔑 Akun Demo Default (Tersedia di Database)

| Peran (Role) | Email | Password | Keterangan |
| :--- | :--- | :--- | :--- |
| **Customer** | `customer@almova.id` | `password123` | Saldo ALMOVA Pay: Rp 450.000 |
| **Driver** | `driver@almova.id` | `password123` | Armada: Toyota Camry Executive (`B 1829 ALV`) |

---

## 📋 Ringkasan Endpoints

Semua endpoint yang memerlukan login harus menyertakan header:
`Authorization: Bearer <token>`

### 1. Autentikasi & Akun
- `POST /api/login` - Masuk sebagai Customer atau Driver
- `POST /api/register` - Daftar akun baru
- `GET /api/user` *(Auth)* - Ambil profil pengguna aktif & saldo
- `POST /api/user/toggle-online` *(Auth)* - Ubah status online/offline mitra driver
- `POST /api/logout` *(Auth)* - Keluar & revoke token

### 2. Kategori Layanan Armada
- `GET /api/services` - Daftar layanan (`ALMOVA Regular`, `ALMOVA Premium`, `ALMOVA Electric`)
- `GET /api/services/{id}` - Detail layanan armada

### 3. Perjalanan & Pemesanan (Trips)
- `GET /api/trips` *(Auth)* - Riwayat perjalanan (bisa filter `?status=Selesai` atau `?status=Aktif`)
- `POST /api/trips` *(Auth)* - Pesan perjalanan baru (mendukung `ALMOVA Pay`, `QRIS Instan`, `Tunai (Cash)`)
- `GET /api/trips/active` *(Auth)* - Ambil trip yang sedang berlangsung / dipantau
- `GET /api/trips/{id}` *(Auth)* - Bukti ringkasan perjalanan & struk
- `POST /api/trips/{id}/status` *(Auth)* - Driver mengubah status (`Aktif`, `Selesai`, `Dibatalkan`)
- `POST /api/trips/{id}/rate` *(Auth)* - Berikan ulasan / rating bintang

### 4. Dompet & Pembayaran (ALMOVA Pay)
- `GET /api/wallet` *(Auth)* - Cek saldo aktif & mutasi riwayat transaksi
- `POST /api/wallet/topup` *(Auth)* - Isi ulang saldo ALMOVA Pay via QRIS / Bank Transfer

### 5. Notifikasi Aplikasi
- `GET /api/notifications` *(Auth)* - Daftar notifikasi pesanan & promo
- `POST /api/notifications/{id}/read` *(Auth)* - Tandai satu notifikasi sudah dibaca
- `POST /api/notifications/read-all` *(Auth)* - Tandai semua sudah dibaca
