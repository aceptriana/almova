@extends('admin.layouts.app')

@section('title', 'Mitra Driver - ALMER CAR Admin Panel')

@section('content')
<div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
    <div>
        <h2 class="text-2xl font-extrabold text-slate-900 tracking-tight">Data Mitra Driver</h2>
        <p class="text-xs text-slate-500 mt-0.5">Kelola armada, verifikasi kendaraan, dan akun mitra pengemudi ALMOVA.</p>
    </div>

    <div class="flex items-center space-x-3">
        <form method="GET" action="{{ route('admin.drivers.index') }}" class="flex items-center space-x-2">
            <div class="relative">
                <input type="text" name="search" value="{{ request('search') }}" placeholder="Cari nama/plat..." class="pl-8 pr-3 py-2 bg-white text-xs rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                <i class="fa-solid fa-magnifying-glass absolute left-2.5 top-1/2 -translate-y-1/2 text-slate-400 text-xs"></i>
            </div>
        </form>
        <a href="{{ route('admin.drivers.create') }}" class="flex items-center space-x-2 px-4 py-2 bg-gold-gradient text-slate-950 font-bold rounded-xl shadow-md shadow-amber-500/20 text-xs hover:brightness-105">
            <i class="fa-solid fa-plus text-xs"></i>
            <span>Tambah Driver</span>
        </a>
    </div>
</div>

<div class="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
    <div class="overflow-x-auto">
        <table class="w-full text-left border-collapse text-xs">
            <thead>
                <tr class="bg-slate-50 border-b border-slate-100 text-slate-500 font-bold uppercase tracking-wider text-[10px]">
                    <th class="p-4">Nama Lengkap</th>
                    <th class="p-4">Kontak / Email</th>
                    <th class="p-4">Plat Kendaraan</th>
                    <th class="p-4">Model Mobil</th>
                    <th class="p-4">Saldo Komisi</th>
                    <th class="p-4">Status</th>
                    <th class="p-4 text-center">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-slate-100">
                @forelse($drivers as $driver)
                <tr class="hover:bg-slate-50/80 transition-colors">
                    <td class="p-4 font-bold text-slate-900 flex items-center space-x-3">
                        <div class="w-8 h-8 rounded-full bg-amber-100 text-amber-800 font-bold flex items-center justify-center text-xs">
                            {{ substr($driver->name, 0, 1) }}
                        </div>
                        <span>{{ $driver->name }}</span>
                    </td>
                    <td class="p-4">
                        <div class="font-medium text-slate-800">{{ $driver->phone }}</div>
                        <div class="text-[10px] text-slate-400">{{ $driver->email }}</div>
                    </td>
                    <td class="p-4 font-extrabold text-slate-900">
                        <span class="px-2 py-0.5 rounded bg-slate-900 text-amber-400 font-mono text-[11px]">{{ $driver->vehicle_plate }}</span>
                    </td>
                    <td class="p-4 text-slate-700">{{ $driver->vehicle_model }}</td>
                    <td class="p-4 font-bold text-emerald-600">Rp {{ number_format($driver->balance, 0, ',', '.') }}</td>
                    <td class="p-4">
                        @if($driver->is_online)
                            <span class="inline-flex items-center space-x-1.5 px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-emerald-100 text-emerald-800">
                                <span class="w-1.5 h-1.5 rounded-full bg-emerald-500"></span>
                                <span>Online</span>
                            </span>
                        @else
                            <span class="inline-flex items-center space-x-1.5 px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-slate-100 text-slate-600">
                                <span class="w-1.5 h-1.5 rounded-full bg-slate-400"></span>
                                <span>Offline</span>
                            </span>
                        @endif
                    </td>
                    <td class="p-4 text-center">
                        <div class="flex items-center justify-center space-x-2">
                            <a href="{{ route('admin.drivers.edit', $driver->id) }}" class="p-1.5 text-slate-400 hover:text-amber-600" title="Edit">
                                <i class="fa-solid fa-pen-to-square"></i>
                            </a>
                            <form action="{{ route('admin.drivers.destroy', $driver->id) }}" method="POST" onsubmit="return confirm('Hapus mitra driver ini?')" class="inline">
                                @csrf
                                @method('DELETE')
                                <button type="submit" class="p-1.5 text-slate-400 hover:text-red-600" title="Hapus">
                                    <i class="fa-solid fa-trash"></i>
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
                @empty
                <tr>
                    <td colspan="7" class="p-8 text-center text-slate-400 text-xs">Belum ada mitra driver terdaftar.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>

    <div class="p-4 border-t border-slate-100">
        {{ $drivers->withQueryString()->links() }}
    </div>
</div>
@endsection

