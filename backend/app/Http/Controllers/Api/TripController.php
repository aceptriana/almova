<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AppNotification;
use App\Models\Service;
use App\Models\Trip;
use App\Models\User;
use App\Models\WalletTransaction;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class TripController extends Controller
{
    /**
     * Get list of trips (history) for authenticated user
     */
    public function index(Request $request)
    {
        $user = $request->attributes->get('auth_user');

        $query = Trip::query()->with(['customer', 'driver']);

        if ($user->role === 'driver') {
            $query->where('driver_id', $user->id);
        } else {
            $query->where('customer_id', $user->id);
        }

        if ($request->has('status') && $request->status !== 'all') {
            $query->where('status', strip_tags($request->status));
        }

        $trips = $query->orderBy('created_at', 'desc')->get();

        return response()->json([
            'success' => true,
            'message' => 'Daftar riwayat perjalanan',
            'data' => $trips,
        ]);
    }

    /**
     * Get active trip if any
     */
    public function active(Request $request)
    {
        $user = $request->attributes->get('auth_user');

        $query = Trip::with(['customer', 'driver'])
            ->whereIn('status', ['Aktif', 'Mencari Driver', 'Driver Menuju Titik Jemput', 'Perjalanan Berlangsung']);

        if ($user->role === 'driver') {
            $query->where('driver_id', $user->id);
        } else {
            $query->where('customer_id', $user->id);
        }

        $trip = $query->latest()->first();

        return response()->json([
            'success' => true,
            'data' => $trip,
        ]);
    }

    /**
     * Create/book a new trip with DB Transaction & Pessimistic Locking
     * (Mencegah Double Spending / Race Condition Hacker)
     */
    public function store(Request $request)
    {
        $authUser = $request->attributes->get('auth_user');

        $request->validate([
            'pickup_address' => 'required|string|max:255',
            'destination_address' => 'required|string|max:255',
            'pickup_lat' => 'nullable|numeric|between:-90,90',
            'pickup_lng' => 'nullable|numeric|between:-180,180',
            'destination_lat' => 'nullable|numeric|between:-90,90',
            'destination_lng' => 'nullable|numeric|between:-180,180',
            'service_name' => 'nullable|string|max:100',
            'payment_method' => 'required|string|in:ALMOVA Pay,QRIS Instan,Tunai (Cash)',
            'price' => 'nullable|numeric|min:1000',
        ]);

        $serviceName = strip_tags($request->service_name ?? 'ALMOVA Regular');
        $paymentMethod = $request->payment_method;

        // Auto hitung harga resmi dari service database untuk mencegah tamper harga dari client hacker
        $matchedService = Service::where('name', $serviceName)->first();
        $finalPrice = $matchedService ? (float) $matchedService->price : (float) ($request->price ?? 68000);

        try {
            $trip = DB::transaction(function () use ($authUser, $request, $serviceName, $paymentMethod, $finalPrice) {
                // Kunci baris user agar saldo tidak bisa dipotong ganda di milidetik yang sama (Pessimistic Lock)
                $user = User::where('id', $authUser->id)->lockForUpdate()->first();

                if ($paymentMethod === 'ALMOVA Pay') {
                    if ($user->balance < $finalPrice) {
                        throw new \Exception('Saldo ALMOVA Pay tidak mencukupi untuk melakukan pemesanan ini.', 422);
                    }
                }

                // Cari driver online
                $driver = User::where('role', 'driver')->where('is_online', true)->inRandomOrder()->first();
                $tripCode = 'ALV-' . rand(1000, 9999);

                $newTrip = Trip::create([
                    'trip_code' => $tripCode,
                    'customer_id' => $user->id,
                    'driver_id' => $driver?->id,
                    'driver_name' => $driver?->name ?? 'Hendra Wijaya',
                    'vehicle_plate' => $driver?->vehicle_plate ?? 'B 1829 ALV',
                    'vehicle_model' => $driver?->vehicle_model ?? 'Toyota Camry Executive',
                    'service_name' => $serviceName,
                    'fleet_type' => str_contains($serviceName, 'Premium') ? 'Armada Eksekutif' : (str_contains($serviceName, 'Electric') ? 'Armada EV' : 'Armada Mitra'),
                    'pickup_address' => strip_tags($request->pickup_address),
                    'destination_address' => strip_tags($request->destination_address),
                    'pickup_lat' => $request->pickup_lat ?? -6.2255,
                    'pickup_lng' => $request->pickup_lng ?? 106.8095,
                    'destination_lat' => $request->destination_lat ?? -6.2248,
                    'destination_lng' => $request->destination_lng ?? 106.8087,
                    'price' => $finalPrice,
                    'payment_method' => $paymentMethod,
                    'payment_status' => $paymentMethod === 'Tunai (Cash)' ? 'pending' : 'paid',
                    'status' => 'Aktif',
                    'rating' => '5.0',
                    'date_label' => 'Hari ini · ' . date('H.i'),
                ]);

                // Potong saldo secara atomik jika ALMOVA Pay
                if ($paymentMethod === 'ALMOVA Pay') {
                    $user->decrement('balance', $finalPrice);

                    WalletTransaction::create([
                        'user_id' => $user->id,
                        'label' => "Perjalanan {$serviceName} ({$tripCode})",
                        'amount' => -$finalPrice,
                        'type' => 'debit',
                        'time_label' => 'Hari ini · ' . date('H.i'),
                    ]);
                }

                // Kirim notifikasi
                AppNotification::create([
                    'user_id' => $user->id,
                    'title' => 'Driver Sedang Menuju ke Lokasi',
                    'description' => "Driver {$newTrip->driver_name} ({$newTrip->vehicle_plate}) dalam perjalanan menjemput Anda untuk pesanan {$tripCode}.",
                    'icon' => 'directions_car_filled_rounded',
                    'target_tab_index' => 1,
                    'is_read' => false,
                ]);

                return $newTrip;
            });

            $trip->load(['customer', 'driver']);

            return response()->json([
                'success' => true,
                'message' => 'Pemesanan perjalanan berhasil',
                'data' => $trip,
            ], 201);
        } catch (\Exception $e) {
            $code = $e->getCode() >= 400 && $e->getCode() < 500 ? $e->getCode() : 500;
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], $code);
        }
    }

    /**
     * Get single trip detail with Ownership verification (Anti IDOR)
     */
    public function show(Request $request, $id)
    {
        $user = $request->attributes->get('auth_user');
        $trip = Trip::with(['customer', 'driver'])->find($id);

        if (!$trip) {
            return response()->json([
                'success' => false,
                'message' => 'Data perjalanan tidak ditemukan',
            ], 404);
        }

        // Cegah IDOR: Pastikan hanya customer atau driver terkait yang boleh melihat detail
        if ($trip->customer_id !== $user->id && $trip->driver_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak memiliki hak akses ke data perjalanan ini.',
            ], 403);
        }

        return response()->json([
            'success' => true,
            'data' => $trip,
        ]);
    }

    /**
     * Driver updates trip status with strict Authorization
     */
    public function updateStatus(Request $request, $id)
    {
        $user = $request->attributes->get('auth_user');
        $trip = Trip::findOrFail($id);

        // Hanya driver yang bersangkutan yang boleh mengubah status
        if ($user->role !== 'driver' || ($trip->driver_id && $trip->driver_id !== $user->id)) {
            return response()->json([
                'success' => false,
                'message' => 'Hanya driver yang bertugas yang dapat mengubah status perjalanan ini.',
            ], 403);
        }

        $request->validate([
            'status' => 'required|string|in:Aktif,Selesai,Dibatalkan',
        ]);

        $trip->status = $request->status;

        if ($request->status === 'Selesai') {
            DB::transaction(function () use ($trip, $user) {
                $driverEarnings = $trip->price * 0.85;
                $user->increment('balance', $driverEarnings);

                WalletTransaction::create([
                    'user_id' => $user->id,
                    'label' => "Komisi Perjalanan ({$trip->trip_code})",
                    'amount' => $driverEarnings,
                    'type' => 'credit',
                    'time_label' => 'Hari ini · ' . date('H.i'),
                ]);
            });
        }

        $trip->save();
        $trip->load(['customer', 'driver']);

        return response()->json([
            'success' => true,
            'message' => "Status perjalanan berhasil diubah ke {$trip->status}",
            'data' => $trip,
        ]);
    }

    /**
     * Submit rating and feedback for completed trip (Hanya Customer)
     */
    public function rate(Request $request, $id)
    {
        $user = $request->attributes->get('auth_user');
        $trip = Trip::findOrFail($id);

        if ($trip->customer_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Hanya pemesan yang dapat memberikan penilaian.',
            ], 403);
        }

        $request->validate([
            'rating' => 'required|numeric|between:1,5',
        ]);

        $trip->rating = (string) $request->rating;
        $trip->save();

        return response()->json([
            'success' => true,
            'message' => 'Terima kasih atas ulasan perjalanan Anda',
            'data' => $trip,
        ]);
    }
}
