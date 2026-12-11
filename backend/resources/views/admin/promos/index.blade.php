@extends('admin.layouts.app')

@section('title', 'Promo & Voucher - ALMER CAR Admin Panel')

@section('content')
<div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
    <div>
        <h2 class="text-2xl font-extrabold text-slate-900 tracking-tight">Promo & Voucher</h2>
        <p class="text-xs text-slate-500 mt-0.5">Kelola diskon perjalanan dan kode promo untuk pelanggan ALMOVA.</p>
    </div>
</div>

<div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
    <!-- Form Tambah Promo -->
    <div class="bg-white p-6 rounded-2xl border border-slate-100 shadow-sm">
        <h3 class="font-bold text-slate-900 text-sm mb-4">Buat Promo Baru</h3>
        <form action="{{ route('admin.promos.store') }}" method="POST" class="space-y-3.5 text-xs">
            @csrf
            <div>
                <label class="block font-bold text-slate-700 mb-1">Kode Promo</label>
                <input type="text" name="code" required placeholder="Contoh: ALMOVABISNIS" class="w-full px-3 py-2 rounded-xl border border-slate-200 uppercase font-mono font-bold focus:outline-none focus:border-amber-400">
            </div>

            <div>
                <label class="block font-bold text-slate-700 mb-1">Judul / Promo Headline</label>
                <input type="text" name="title" required placeholder="Diskon 20% Eksekutif SCBD" class="w-full px-3 py-2 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
            </div>

            <div class="grid grid-cols-2 gap-3">
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Diskon (%)</label>
                    <input type="number" name="discount_percent" min="1" max="100" value="20" required class="w-full px-3 py-2 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                </div>
                <div>
                    <label class="block font-bold text-slate-700 mb-1">Maks. Potongan (Rp)</label>
                    <input type="number" name="max_discount" min="1000" value="25000" required class="w-full px-3 py-2 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
                </div>
            </div>

            <div>
                <label class="block font-bold text-slate-700 mb-1">Berlaku Hingga</label>
                <input type="date" name="valid_until" class="w-full px-3 py-2 rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
            </div>

            <button type="submit" class="w-full py-2.5 bg-gold-gradient text-slate-950 font-bold rounded-xl shadow-md shadow-amber-500/20 hover:brightness-105 active:scale-95 text-xs transition-all">
                Simpan Promo
            </button>
        </form>
    </div>

    <!-- Tabel Daftar Promo -->
    <div class="lg:col-span-2 bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden flex flex-col justify-between">
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse text-xs">
                <thead>
                    <tr class="bg-slate-50 border-b border-slate-100 text-slate-500 font-bold uppercase tracking-wider text-[10px]">
                        <th class="p-4">Kode</th>
                        <th class="p-4">Judul Promo</th>
                        <th class="p-4">Diskon</th>
                        <th class="p-4">Maks Potongan</th>
                        <th class="p-4">Status</th>
                        <th class="p-4 text-center">Aksi</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-slate-100">
                    @forelse($promos as $promo)
                    <tr class="hover:bg-slate-50/80 transition-colors">
                        <td class="p-4 font-mono font-extrabold text-amber-600">{{ $promo->code }}</td>
                        <td class="p-4 font-semibold text-slate-800">{{ $promo->title }}</td>
                        <td class="p-4 font-bold text-emerald-600">{{ $promo->discount_percent }}%</td>
                        <td class="p-4 text-slate-700">Rp {{ number_format($promo->max_discount, 0, ',', '.') }}</td>
                        <td class="p-4">
                            @if($promo->is_active)
                                <span class="px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-emerald-100 text-emerald-800">Aktif</span>
                            @else
                                <span class="px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-slate-100 text-slate-500">Nonaktif</span>
                            @endif
                        </td>
                        <td class="p-4 text-center">
                            <div class="flex items-center justify-center space-x-2">
                                <form action="{{ route('admin.promos.toggle', $promo->id) }}" method="POST" class="inline">
                                    @csrf
                                    <button type="submit" class="p-1.5 text-slate-500 hover:text-amber-600" title="Ubah Status">
                                        <i class="fa-solid fa-power-off text-xs"></i>
                                    </button>
                                </form>
                                <form action="{{ route('admin.promos.destroy', $promo->id) }}" method="POST" onsubmit="return confirm('Hapus promo ini?')" class="inline">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="p-1.5 text-slate-400 hover:text-red-600" title="Hapus">
                                        <i class="fa-solid fa-trash text-xs"></i>
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="6" class="p-8 text-center text-slate-400 text-xs">Belum ada promo ditambahkan.</td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>

        <div class="p-4 border-t border-slate-100">
            {{ $promos->links() }}
        </div>
    </div>
</div>
@endsection

