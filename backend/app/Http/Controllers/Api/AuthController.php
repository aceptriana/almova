<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Email atau kata sandi tidak sesuai',
            ], 401);
        }

        // Generate or reuse token
        if (!$user->api_token) {
            $user->api_token = Str::random(60);
            $user->save();
        }

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil',
            'data' => [
                'token' => $user->api_token,
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'role' => $user->role,
                    'balance' => (float) $user->balance,
                    'vehicle_plate' => $user->vehicle_plate,
                    'vehicle_model' => $user->vehicle_model,
                    'is_online' => (bool) $user->is_online,
                ],
            ],
        ]);
    }

    public function register(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:6',
            'phone' => 'nullable|string',
            'role' => 'nullable|in:customer,driver',
        ]);

        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'phone' => $request->phone,
            'role' => $request->role ?? 'customer',
            'password' => Hash::make($request->password),
            'balance' => 0,
            'is_online' => true,
            'api_token' => Str::random(60),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pendaftaran akun berhasil',
            'data' => [
                'token' => $user->api_token,
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'role' => $user->role,
                    'balance' => (float) $user->balance,
                ],
            ],
        ], 201);
    }

    public function me(Request $request)
    {
        $user = $request->attributes->get('auth_user');

        return response()->json([
            'success' => true,
            'data' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->phone,
                'role' => $user->role,
                'balance' => (float) $user->balance,
                'vehicle_plate' => $user->vehicle_plate,
                'vehicle_model' => $user->vehicle_model,
                'is_online' => (bool) $user->is_online,
            ],
        ]);
    }

    public function toggleOnline(Request $request)
    {
        $user = $request->attributes->get('auth_user');
        $user->is_online = !$user->is_online;
        $user->save();

        return response()->json([
            'success' => true,
            'message' => 'Status driver diperbarui',
            'data' => [
                'is_online' => (bool) $user->is_online,
            ],
        ]);
    }

    public function logout(Request $request)
    {
        $user = $request->attributes->get('auth_user');
        if ($user) {
            $user->api_token = null;
            $user->save();
        }

        return response()->json([
            'success' => true,
            'message' => 'Logout berhasil',
        ]);
    }
}

