@extends('admin.layouts.app')

@section('title', 'Edit Mitra Driver - ALMER CAR Admin Panel')

@section('content')
<div class="max-w-2xl mx-auto">
    <div class="mb-6 flex items-center space-x-3">
        <a href="{{ route('admin.drivers.index') }}" class="p-2 bg-white rounded-xl border border-slate-200 text-slate-600 hover:text-slate-900">
            <i class="fa-solid fa-arrow-left"></i>
        </a>
        <div>
            <h2 class="text-2xl font-extrabold text-slate-900 tracking-tight">Edit Driver: {{ $driver->name }}</h2>
            <p class="text-xs text-slate-500">Perbarui data kontak atau kendaraan mitra driver.</p>
        </div>
    </div>

    <div class="bg-white p-6 sm:p-8 rounded-2xl border border-slate-100 shadow-sm">
        <form action="{{ route('admin.drivers.update', $driver->id) }}" method="POST" class="space-y-4 text-xs">
            @csrf
            @method('PUT')
            <div>
                <label class="block font-bold text-slate-700 mb-1">Nama Lengkap</label>
                <input type="text" name="name" value="{{ old('name', $driver->name) }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
            </div>

            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Email</label>
                    <input type="email" name="email" value="{{ old('email', $driver->email) }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                </div>
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Nomor WhatsApp / HP</label>
                    <input type="text" name="phone" value="{{ old('phone', $driver->phone) }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                </div>
            </div>

            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Plat Nomor Kendaraan</label>
                    <input type="text" name="vehicle_plate" value="{{ old('vehicle_plate', $driver->vehicle_plate) }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 uppercase font-mono focus:outline-none focus:border-amber-400">
                </div>
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Model & Tipe Mobil</label>
                    <input type="text" name="vehicle_model" value="{{ old('vehicle_model', $driver->vehicle_model) }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                </div>
            </div>

            <div>
                <label class="block font-bold text-slate-700 mb-1">Ganti Password (Kosongkan jika tidak diubah)</label>
                <input type="password" name="password" placeholder="Kosongkan jika tidak ingin mengubah password" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
            </div>

            <div class="pt-4 border-t border-slate-100 flex justify-end space-x-3">
                <a href="{{ route('admin.drivers.index') }}" class="px-4 py-2.5 rounded-xl border border-slate-200 font-bold text-slate-600 hover:bg-slate-50">Batal</a>
                <button type="submit" class="px-5 py-2.5 rounded-xl bg-gold-gradient text-slate-950 font-bold shadow-md shadow-amber-500/20 hover:brightness-105">Perbarui Data</button>
            </div>
        </form>
    </div>
</div>
@endsection

