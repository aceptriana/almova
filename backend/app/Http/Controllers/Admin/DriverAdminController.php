<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class DriverAdminController extends Controller
{
    public function index(Request $request)
    {
        $query = User::where('role', 'driver')->latest();

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('name', 'like', "%$s%")
                  ->orWhere('phone', 'like', "%$s%")
                  ->orWhere('vehicle_plate', 'like', "%$s%")
                  ->orWhere('vehicle_model', 'like', "%$s%");
            });
        }

        $drivers = $query->paginate(10);

        return view('admin.drivers.index', compact('drivers'));
    }

    public function create()
    {
        return view('admin.drivers.create');
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'phone' => 'required|string|max:20',
            'vehicle_plate' => 'required|string|max:20',
            'vehicle_model' => 'required|string|max:255',
            'password' => 'required|string|min:6',
        ]);

        User::create([
            'name' => $request->name,
            'email' => $request->email,
            'phone' => $request->phone,
            'role' => 'driver',
            'vehicle_plate' => strtoupper($request->vehicle_plate),
            'vehicle_model' => $request->vehicle_model,
            'balance' => $request->balance ?? 0,
            'is_online' => true,
            'password' => Hash::make($request->password),
            'api_token' => Str::random(60),
        ]);

        return redirect()->route('admin.drivers.index')->with('success', 'Mitra driver berhasil ditambahkan.');
    }

    public function edit($id)
    {
        $driver = User::where('role', 'driver')->findOrFail($id);
        return view('admin.drivers.edit', compact('driver'));
    }

    public function update(Request $request, $id)
    {
        $driver = User::where('role', 'driver')->findOrFail($id);

        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email,' . $driver->id,
            'phone' => 'required|string|max:20',
            'vehicle_plate' => 'required|string|max:20',
            'vehicle_model' => 'required|string|max:255',
        ]);

        $driver->name = $request->name;
        $driver->email = $request->email;
        $driver->phone = $request->phone;
        $driver->vehicle_plate = strtoupper($request->vehicle_plate);
        $driver->vehicle_model = $request->vehicle_model;
        if ($request->filled('password')) {
            $driver->password = Hash::make($request->password);
        }
        $driver->save();

        return redirect()->route('admin.drivers.index')->with('success', 'Data mitra driver berhasil diperbarui.');
    }

    public function destroy($id)
    {
        $driver = User::where('role', 'driver')->findOrFail($id);
        $driver->delete();

        return redirect()->route('admin.drivers.index')->with('success', 'Data mitra driver berhasil dihapus.');
    }
}

