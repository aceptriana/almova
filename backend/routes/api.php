<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\ServiceController;
use App\Http\Controllers\Api\TripController;
use App\Http\Controllers\Api\WalletController;
use App\Http\Middleware\AuthenticateWithApiToken;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| ALMOVA REST API Routes (Hardened & Secured)
|--------------------------------------------------------------------------
*/

// Public Routes dengan Rate Limiting Ketat (Mencegah Brute Force & DDoS)
Route::middleware(['throttle:10,1'])->group(function () {
    Route::post('/login', [AuthController::class, 'login']);
    Route::post('/register', [AuthController::class, 'register']);
});

Route::middleware(['throttle:60,1'])->group(function () {
    Route::get('/services', [ServiceController::class, 'index']);
    Route::get('/services/{id}', [ServiceController::class, 'show']);
});

// Protected Routes (Token Auth + Anti-Spam Throttle)
Route::middleware([AuthenticateWithApiToken::class, 'throttle:120,1'])->group(function () {
    // User Profile
    Route::get('/user', [AuthController::class, 'me']);
    Route::post('/user/toggle-online', [AuthController::class, 'toggleOnline']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // Trips (Customer & Driver)
    Route::get('/trips', [TripController::class, 'index']);
    Route::post('/trips', [TripController::class, 'store']); // Dilindungi Database Lock
    Route::get('/trips/active', [TripController::class, 'active']);
    Route::get('/trips/{id}', [TripController::class, 'show']);
    Route::post('/trips/{id}/status', [TripController::class, 'updateStatus']);
    Route::post('/trips/{id}/rate', [TripController::class, 'rate']);

    // Wallet & Payments (ALMOVA Pay, QRIS, etc.)
    Route::get('/wallet', [WalletController::class, 'index']);
    Route::post('/wallet/topup', [WalletController::class, 'topUp']);

    // Notifications
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::post('/notifications/{id}/read', [NotificationController::class, 'markRead']);
    Route::post('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);
});
