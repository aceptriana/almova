<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Trip;
use App\Models\User;
use App\Models\Service;
use Illuminate\Http\Request;

class TripAdminController extends Controller
{
    public function index(Request $request)
    {
        $query = Trip::with(['customer', 'driver'])->latest();

        if ($request->filled('status') && $request->status !== 'all') {
            $query->where('status', $request->status);
        }

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('trip_code', 'like', "%$s%")
                  ->orWhere('driver_name', 'like', "%$s%")
                  ->orWhere('pickup_address', 'like', "%$s%")
                  ->orWhere('destination_address', 'like', "%$s%");
            });
        }

        $trips = $query->paginate(10);

        return view('admin.trips.index', compact('trips'));
    }

    public function show($id)
    {
        $trip = Trip::with(['customer', 'driver'])->findOrFail($id);
        return view('admin.trips.show', compact('trip'));
    }

    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status' => 'required|in:Aktif,Selesai,Dibatalkan',
        ]);

        $trip = Trip::findOrFail($id);
        $trip->status = $request->status;
        $trip->save();

        return redirect()->back()->with('success', "Status perjalanan {$trip->trip_code} berhasil diperbarui.");
    }

    public function destroy($id)
    {
        $trip = Trip::findOrFail($id);
        $trip->delete();

        return redirect()->route('admin.trips.index')->with('success', 'Data perjalanan berhasil dihapus.');
    }
}

