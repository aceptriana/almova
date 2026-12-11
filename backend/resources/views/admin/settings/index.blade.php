@extends('admin.layouts.app')

@section('title', 'Pengaturan Sistem - ALMER CAR Admin Panel')

@section('content')
<div class="max-w-3xl mx-auto">
    <div class="mb-6">
        <h2 class="text-2xl font-extrabold text-slate-900 tracking-tight">Pengaturan Platform</h2>
        <p class="text-xs text-slate-500 mt-0.5">Konfigurasi umum aplikasi, komisi mitra, dan profil perusahaan.</p>
    </div>

    <div class="bg-white p-6 sm:p-8 rounded-2xl border border-slate-100 shadow-sm">
        <form action="{{ route('admin.settings.update') }}" method="POST" class="space-y-4 text-xs">
            @csrf
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Nama Aplikasi</label>
                    <input type="text" name="app_name" value="{{ old('app_name', $setting->app_name ?? 'ALMOVA') }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                </div>
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Tagline</label>
                    <input type="text" name="app_tagline" value="{{ old('app_tagline', $setting->app_tagline ?? 'Ride Beyond') }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                </div>
            </div>

            <div>
                <label class="block font-bold text-slate-700 mb-1">Nama Perusahaan / Legal</label>
                <input type="text" name="company_name" value="{{ old('company_name', $setting->company_name ?? 'PT Alfatih Meridian Group') }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
            </div>

            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Email Layanan Pelanggan</label>
                    <input type="email" name="support_email" value="{{ old('support_email', $setting->support_email ?? 'support@almova.id') }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                </div>
                <div>
                    <label class="block font-bold text-slate-700 mb-1">WhatsApp CS / Helpline</label>
                    <input type="text" name="support_phone" value="{{ old('support_phone', $setting->support_phone ?? '081288990011') }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                </div>
            </div>

            <div class="p-4 rounded-xl bg-amber-50/70 border border-amber-200/60">
                <label class="block font-bold text-slate-800 mb-1">Potongan Komisi Platform (%)</label>
                <input type="number" step="0.01" name="driver_commission_percent" value="{{ old('driver_commission_percent', $setting->driver_commission_percent ?? 15.00) }}" required class="w-48 px-3.5 py-2 rounded-xl border border-amber-300 bg-white font-bold text-slate-900 focus:outline-none">
                <p class="text-[10px] text-slate-500 mt-1">Persentase potongan per perjalanan dari total biaya sebelum ditransfer ke dompet driver.</p>
            </div>

            <div class="pt-4 border-t border-slate-100 flex justify-end">
                <button type="submit" class="px-5 py-2.5 rounded-xl bg-gold-gradient text-slate-950 font-bold shadow-md shadow-amber-500/20 hover:brightness-105">
                    Simpan Pengaturan
                </button>
            </div>
        </form>
    </div>
</div>
@endsection

