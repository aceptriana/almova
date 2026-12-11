@extends('admin.layouts.app')

@section('title', 'Tambah Mitra Driver - ALMER CAR Admin Panel')

@section('content')
<div class="max-w-2xl mx-auto">
    <div class="mb-6 flex items-center space-x-3">
        <a href="{{ route('admin.drivers.index') }}" class="p-2 bg-white rounded-xl border border-slate-200 text-slate-600 hover:text-slate-900">
            <i class="fa-solid fa-arrow-left"></i>
        </a>
        <div>
            <h2 class="text-2xl font-extrabold text-slate-900 tracking-tight">Tambah Driver Baru</h2>
            <p class="text-xs text-slate-500">Daftarkan mitra pengemudi dan armadanya.</p>
        </div>
    </div>

    <div class="bg-white p-6 sm:p-8 rounded-2xl border border-slate-100 shadow-sm">
        <form action="{{ route('admin.drivers.store') }}" method="POST" class="space-y-4 text-xs">
            @csrf
            <div>
                <label class="block font-bold text-slate-700 mb-1">Nama Lengkap</label>
                <input type="text" name="name" value="{{ old('name') }}" required placeholder="Contoh: Hendra Wijaya" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                @error('name') <span class="text-red-500 text-[10px]">{{ $message }}</span> @enderror
            </div>

            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Email</label>
                    <input type="email" name="email" value="{{ old('email') }}" required placeholder="driver@almova.id" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                    @error('email') <span class="text-red-500 text-[10px]">{{ $message }}</span> @enderror
                </div>
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Nomor WhatsApp / HP</label>
                    <input type="text" name="phone" value="{{ old('phone') }}" required placeholder="0813xxxxxxxx" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                    @error('phone') <span class="text-red-500 text-[10px]">{{ $message }}</span> @enderror
                </div>
            </div>

            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Plat Nomor Kendaraan</label>
                    <input type="text" name="vehicle_plate" value="{{ old('vehicle_plate') }}" required placeholder="B 1829 ALV" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 uppercase font-mono focus:outline-none focus:border-amber-400">
                    @error('vehicle_plate') <span class="text-red-500 text-[10px]">{{ $message }}</span> @enderror
                </div>
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Model & Tipe Mobil</label>
                    <input type="text" name="vehicle_model" value="{{ old('vehicle_model') }}" required placeholder="Toyota Camry Executive · Hitam" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                    @error('vehicle_model') <span class="text-red-500 text-[10px]">{{ $message }}</span> @enderror
                </div>
            </div>

            <div>
                <label class="block font-bold text-slate-700 mb-1">Kata Sandi Akun</label>
                <input type="password" name="password" required placeholder="Minimal 6 karakter" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                @error('password') <span class="text-red-500 text-[10px]">{{ $message }}</span> @enderror
            </div>

            <div class="pt-4 border-t border-slate-100 flex justify-end space-x-3">
                <a href="{{ route('admin.drivers.index') }}" class="px-4 py-2.5 rounded-xl border border-slate-200 font-bold text-slate-600 hover:bg-slate-50">Batal</a>
                <button type="submit" class="px-5 py-2.5 rounded-xl bg-gold-gradient text-slate-950 font-bold shadow-md shadow-amber-500/20 hover:brightness-105">Simpan Driver</button>
            </div>
        </form>
    </div>
</div>
@endsection

