@extends('admin.layouts.app')

@section('title', 'Daftar Perjalanan - ALMER CAR Admin Panel')

@section('content')
<div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
    <div>
        <h2 class="text-2xl font-extrabold text-slate-900 tracking-tight">Manajemen Perjalanan</h2>
        <p class="text-xs text-slate-500 mt-0.5">Pantau dan kelola seluruh transaksi pesanan perjalanan ALMOVA.</p>
    </div>

    <!-- Filter & Search Bar -->
    <form method="GET" action="{{ route('admin.trips.index') }}" class="flex items-center space-x-2">
        <select name="status" onchange="this.form.submit()" class="px-3 py-2 bg-white text-xs font-semibold rounded-xl border border-slate-200 text-slate-700 focus:outline-none">
            <option value="all" {{ request('status') == 'all' ? 'selected' : '' }}>Semua Status</option>
            <option value="Aktif" {{ request('status') == 'Aktif' ? 'selected' : '' }}>Aktif</option>
            <option value="Selesai" {{ request('status') == 'Selesai' ? 'selected' : '' }}>Selesai</option>
            <option value="Dibatalkan" {{ request('status') == 'Dibatalkan' ? 'selected' : '' }}>Dibatalkan</option>
        </select>
        <div class="relative">
            <input type="text" name="search" value="{{ request('search') }}" placeholder="Cari kode/driver..." class="pl-8 pr-3 py-2 bg-white text-xs rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
            <i class="fa-solid fa-magnifying-glass absolute left-2.5 top-1/2 -translate-y-1/2 text-slate-400 text-xs"></i>
        </div>
        <button type="submit" class="px-3 py-2 bg-slate-900 text-white rounded-xl text-xs font-semibold">Cari</button>
    </form>
</div>

<!-- Table Card -->
<div class="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
    <div class="overflow-x-auto">
        <table class="w-full text-left border-collapse text-xs">
            <thead>
                <tr class="bg-slate-50 border-b border-slate-100 text-slate-500 font-bold uppercase tracking-wider text-[10px]">
                    <th class="p-4">Kode Order</th>
                    <th class="p-4">Pelanggan</th>
                    <th class="p-4">Mitra Driver</th>
                    <th class="p-4">Layanan</th>
                    <th class="p-4">Tarif</th>
                    <th class="p-4">Pembayaran</th>
                    <th class="p-4">Status</th>
                    <th class="p-4 text-center">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-slate-100">
                @forelse($trips as $trip)
                <tr class="hover:bg-slate-50/80 transition-colors">
                    <td class="p-4 font-bold text-amber-600">{{ $trip->trip_code }}</td>
                    <td class="p-4">
                        <div class="font-semibold text-slate-800">{{ $trip->customer?->name ?? 'Tamu' }}</div>
                        <div class="text-[10px] text-slate-400">{{ $trip->customer?->phone ?? '-' }}</div>
                    </td>
                    <td class="p-4">
                        <div class="font-semibold text-slate-800">{{ $trip->driver_name }}</div>
                        <div class="text-[10px] text-slate-400">{{ $trip->vehicle_plate }} · {{ $trip->vehicle_model }}</div>
                    </td>
                    <td class="p-4">
                        <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-amber-50 text-amber-800 border border-amber-200">
                            {{ $trip->service_name }}
                        </span>
                    </td>
                    <td class="p-4 font-bold text-slate-900">Rp {{ number_format($trip->price, 0, ',', '.') }}</td>
                    <td class="p-4">
                        <span class="text-slate-600 font-medium">{{ $trip->payment_method }}</span>
                        <div class="text-[10px] {{ $trip->payment_status == 'paid' ? 'text-emerald-600 font-bold' : 'text-amber-600' }}">{{ strtoupper($trip->payment_status) }}</div>
                    </td>
                    <td class="p-4">
                        @if($trip->status == 'Selesai')
                            <span class="px-2.5 py-1 rounded-full text-[10px] font-bold bg-emerald-100 text-emerald-800">Selesai</span>
                        @elseif($trip->status == 'Aktif')
                            <span class="px-2.5 py-1 rounded-full text-[10px] font-bold bg-amber-100 text-amber-800">Aktif</span>
                        @else
                            <span class="px-2.5 py-1 rounded-full text-[10px] font-bold bg-red-100 text-red-800">Dibatalkan</span>
                        @endif
                    </td>
                    <td class="p-4 text-center">
                        <div class="flex items-center justify-center space-x-1">
                            <a href="{{ route('admin.trips.show', $trip->id) }}" class="p-1.5 text-slate-500 hover:text-amber-600" title="Detail">
                                <i class="fa-solid fa-eye text-sm"></i>
                            </a>
                            <form action="{{ route('admin.trips.destroy', $trip->id) }}" method="POST" onsubmit="return confirm('Hapus data perjalanan ini?')" class="inline">
                                @csrf
                                @method('DELETE')
                                <button type="submit" class="p-1.5 text-slate-400 hover:text-red-600" title="Hapus">
                                    <i class="fa-solid fa-trash text-sm"></i>
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
                @empty
                <tr>
                    <td colspan="8" class="p-8 text-center text-slate-400 text-xs">Belum ada data perjalanan ditemukan.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>

    <!-- Pagination -->
    <div class="p-4 border-t border-slate-100 flex items-center justify-between text-xs text-slate-500">
        {{ $trips->withQueryString()->links() }}
    </div>
</div>
@endsection

