@extends('admin.layouts.app')

@section('title', 'Detail Perjalanan ' . $trip->trip_code . ' - ALMER CAR Admin Panel')

@section('content')
<div class="mb-6 flex items-center justify-between">
    <div class="flex items-center space-x-3">
        <a href="{{ route('admin.trips.index') }}" class="p-2 bg-white rounded-xl border border-slate-200 text-slate-600 hover:text-slate-900">
            <i class="fa-solid fa-arrow-left"></i>
        </a>
        <div>
            <h2 class="text-2xl font-extrabold text-slate-900 tracking-tight">Detail Perjalanan {{ $trip->trip_code }}</h2>
            <p class="text-xs text-slate-500">Dibuat pada {{ $trip->created_at->format('d M Y, H:i') }}</p>
        </div>
    </div>

    <!-- Update Status Action Form -->
    <form action="{{ route('admin.trips.updateStatus', $trip->id) }}" method="POST" class="flex items-center space-x-2">
        @csrf
        <select name="status" class="px-3 py-2 bg-white rounded-xl border border-slate-200 text-xs font-semibold text-slate-800">
            <option value="Aktif" {{ $trip->status == 'Aktif' ? 'selected' : '' }}>Aktif</option>
            <option value="Selesai" {{ $trip->status == 'Selesai' ? 'selected' : '' }}>Selesai</option>
            <option value="Dibatalkan" {{ $trip->status == 'Dibatalkan' ? 'selected' : '' }}>Dibatalkan</option>
        </select>
        <button type="submit" class="px-4 py-2 bg-slate-900 text-white font-bold rounded-xl text-xs hover:bg-slate-800">Ubah Status</button>
    </form>
</div>

<div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
    <!-- Rincian Lokasi & Rute -->
    <div class="lg:col-span-2 bg-white p-6 rounded-2xl border border-slate-100 shadow-sm space-y-6">
        <h3 class="font-bold text-slate-900 text-base border-b border-slate-100 pb-3">Rute & Titik Penjemputan</h3>
        
        <div class="space-y-4">
            <div class="flex items-start space-x-3">
                <div class="w-7 h-7 rounded-full bg-blue-100 text-blue-600 flex items-center justify-center text-xs flex-shrink-0 mt-0.5">
                    <i class="fa-solid fa-location-dot"></i>
                </div>
                <div>
                    <span class="text-[10px] uppercase font-bold text-slate-400">Titik Penjemputan</span>
                    <p class="text-xs font-semibold text-slate-800 mt-0.5">{{ $trip->pickup_address }}</p>
                    <span class="text-[10px] text-slate-400">Lat: {{ $trip->pickup_lat ?? '-' }}, Lng: {{ $trip->pickup_lng ?? '-' }}</span>
                </div>
            </div>

            <div class="flex items-start space-x-3">
                <div class="w-7 h-7 rounded-full bg-amber-100 text-amber-600 flex items-center justify-center text-xs flex-shrink-0 mt-0.5">
                    <i class="fa-solid fa-flag-checkered"></i>
                </div>
                <div>
                    <span class="text-[10px] uppercase font-bold text-slate-400">Tujuan Akhir</span>
                    <p class="text-xs font-semibold text-slate-800 mt-0.5">{{ $trip->destination_address }}</p>
                    <span class="text-[10px] text-slate-400">Lat: {{ $trip->destination_lat ?? '-' }}, Lng: {{ $trip->destination_lng ?? '-' }}</span>
                </div>
            </div>
        </div>

        <div class="pt-4 border-t border-slate-100">
            <h4 class="text-xs font-bold text-slate-700 mb-2">Informasi Kendaraan & Layanan</h4>
            <div class="grid grid-cols-2 sm:grid-cols-3 gap-3 text-xs">
                <div class="p-3 bg-slate-50 rounded-xl">
                    <span class="text-[10px] text-slate-400">Layanan</span>
                    <p class="font-bold text-slate-800">{{ $trip->service_name }}</p>
                </div>
                <div class="p-3 bg-slate-50 rounded-xl">
                    <span class="text-[10px] text-slate-400">Kendaraan</span>
                    <p class="font-bold text-slate-800">{{ $trip->vehicle_model }}</p>
                </div>
                <div class="p-3 bg-slate-50 rounded-xl">
                    <span class="text-[10px] text-slate-400">Nomor Polisi</span>
                    <p class="font-bold text-slate-800">{{ $trip->vehicle_plate }}</p>
                </div>
            </div>
        </div>
    </div>

    <!-- Rincian Pembayaran & Pihak Terlibat -->
    <div class="space-y-6">
        <div class="bg-white p-6 rounded-2xl border border-slate-100 shadow-sm space-y-4">
            <h3 class="font-bold text-slate-900 text-base border-b border-slate-100 pb-3">Rincian Tarif</h3>
            
            <div class="flex justify-between items-center text-xs">
                <span class="text-slate-500">Tarif Layanan</span>
                <span class="font-bold text-slate-900">Rp {{ number_format($trip->price, 0, ',', '.') }}</span>
            </div>
            <div class="flex justify-between items-center text-xs">
                <span class="text-slate-500">Metode Bayar</span>
                <span class="font-semibold text-slate-800">{{ $trip->payment_method }}</span>
            </div>
            <div class="flex justify-between items-center text-xs">
                <span class="text-slate-500">Status Pembayaran</span>
                <span class="font-bold uppercase text-[10px] {{ $trip->payment_status == 'paid' ? 'text-emerald-600' : 'text-amber-600' }}">{{ $trip->payment_status }}</span>
            </div>
            <div class="flex justify-between items-center text-xs border-t border-slate-100 pt-3">
                <span class="font-bold text-slate-900">Total Biaya</span>
                <span class="text-base font-extrabold text-amber-600">Rp {{ number_format($trip->price, 0, ',', '.') }}</span>
            </div>
        </div>

        <div class="bg-white p-6 rounded-2xl border border-slate-100 shadow-sm space-y-3">
            <h3 class="font-bold text-slate-900 text-sm border-b border-slate-100 pb-2">Pengemudi & Pelanggan</h3>
            <div class="text-xs">
                <span class="text-slate-400 text-[10px]">Pelanggan</span>
                <p class="font-bold text-slate-800">{{ $trip->customer?->name ?? 'Tamu' }}</p>
                <p class="text-slate-500 text-[11px]">{{ $trip->customer?->phone ?? '-' }}</p>
            </div>
            <div class="text-xs pt-2 border-t border-slate-50">
                <span class="text-slate-400 text-[10px]">Mitra Pengemudi</span>
                <p class="font-bold text-slate-800">{{ $trip->driver_name }}</p>
                <p class="text-slate-500 text-[11px]">{{ $trip->vehicle_plate }}</p>
            </div>
        </div>
    </div>
</div>
@endsection

