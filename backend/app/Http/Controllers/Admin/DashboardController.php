<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Service;
use App\Models\Trip;
use App\Models\User;
use App\Models\WalletTransaction;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function index()
    {
        $totalTrips = Trip::count();
        $totalRevenue = Trip::where('status', 'Selesai')->sum('price');
        $activeDrivers = User::where('role', 'driver')->where('is_online', true)->count();
        $totalDrivers = User::where('role', 'driver')->count();
        $totalCustomers = User::where('role', 'customer')->count();

        // Riwayat aktivitas terbaru
        $recentTrips = Trip::with(['customer', 'driver'])->latest()->take(6)->get();

        // Distribusi armada
        $regularCount = Trip::where('service_name', 'like', '%Regular%')->count();
        $premiumCount = Trip::where('service_name', 'like', '%Premium%')->count();
        $electricCount = Trip::where('service_name', 'like', '%Electric%')->count();

        return view('admin.dashboard.index', compact(
            'totalTrips',
            'totalRevenue',
            'activeDrivers',
            'totalDrivers',
            'totalCustomers',
            'recentTrips',
            'regularCount',
            'premiumCount',
            'electricCount'
        ));
    }
}

