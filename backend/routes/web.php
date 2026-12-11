<?php

use App\Http\Controllers\Admin\CustomerAdminController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\DriverAdminController;
use App\Http\Controllers\Admin\PromoAdminController;
use App\Http\Controllers\Admin\SettingAdminController;
use App\Http\Controllers\Admin\TransactionAdminController;
use App\Http\Controllers\Admin\TripAdminController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Web Routes - ALMOVA Admin Panel & Landing
|--------------------------------------------------------------------------
*/

Route::get('/', function () {
    return redirect()->route('admin.dashboard');
});

Route::prefix('admin')->name('admin.')->group(function () {
    // Dashboard Utama
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');

    // CRUD & Manajemen Perjalanan (Trips)
    Route::get('/trips', [TripAdminController::class, 'index'])->name('trips.index');
    Route::get('/trips/{id}', [TripAdminController::class, 'show'])->name('trips.show');
    Route::post('/trips/{id}/status', [TripAdminController::class, 'updateStatus'])->name('trips.updateStatus');
    Route::delete('/trips/{id}', [TripAdminController::class, 'destroy'])->name('trips.destroy');

    // CRUD & Manajemen Mitra Driver
    Route::resource('drivers', DriverAdminController::class);

    // Manajemen Pelanggan
    Route::get('/customers', [CustomerAdminController::class, 'index'])->name('customers.index');

    // Manajemen Transaksi & Keuangan
    Route::get('/transactions', [TransactionAdminController::class, 'index'])->name('transactions.index');

    // Promo & Voucher
    Route::get('/promos', [PromoAdminController::class, 'index'])->name('promos.index');
    Route::post('/promos', [PromoAdminController::class, 'store'])->name('promos.store');
    Route::post('/promos/{id}/toggle', [PromoAdminController::class, 'toggle'])->name('promos.toggle');
    Route::delete('/promos/{id}', [PromoAdminController::class, 'destroy'])->name('promos.destroy');

    // Pengaturan Sistem
    Route::get('/settings', [SettingAdminController::class, 'index'])->name('settings.index');
    Route::post('/settings', [SettingAdminController::class, 'update'])->name('settings.update');
});
