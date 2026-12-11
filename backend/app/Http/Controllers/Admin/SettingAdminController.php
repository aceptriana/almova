<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class SettingAdminController extends Controller
{
    public function index()
    {
        $setting = DB::table('app_settings')->first();

        if (!$setting) {
            DB::table('app_settings')->insert([
                'app_name' => 'ALMOVA',
                'app_tagline' => 'Ride Beyond · Digital Mobility',
                'company_name' => 'PT Alfatih Meridian Group',
                'support_email' => 'support@almova.id',
                'support_phone' => '081288990011',
                'driver_commission_percent' => 15.00,
                'maintenance_mode' => false,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            $setting = DB::table('app_settings')->first();
        }

        return view('admin.settings.index', compact('setting'));
    }

    public function update(Request $request)
    {
        $request->validate([
            'app_name' => 'required|string|max:100',
            'app_tagline' => 'required|string|max:255',
            'company_name' => 'required|string|max:255',
            'support_email' => 'required|email|max:100',
            'support_phone' => 'required|string|max:20',
            'driver_commission_percent' => 'required|numeric|between:0,100',
        ]);

        DB::table('app_settings')->where('id', 1)->update([
            'app_name' => $request->app_name,
            'app_tagline' => $request->app_tagline,
            'company_name' => $request->company_name,
            'support_email' => $request->support_email,
            'support_phone' => $request->support_phone,
            'driver_commission_percent' => $request->driver_commission_percent,
            'maintenance_mode' => $request->has('maintenance_mode'),
            'updated_at' => now(),
        ]);

        return redirect()->back()->with('success', 'Pengaturan sistem berhasil diperbarui.');
    }
}

