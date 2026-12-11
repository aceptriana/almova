@extends('admin.layouts.app')

@section('title', 'Data Pelanggan - ALMER CAR Admin Panel')

@section('content')
<div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
    <div>
        <h2 class="text-2xl font-extrabold text-slate-900 tracking-tight">Data Pelanggan</h2>
        <p class="text-xs text-slate-500 mt-0.5">Daftar pengguna aktif aplikasi ALMOVA.</p>
    </div>

    <form method="GET" action="{{ route('admin.customers.index') }}" class="flex items-center space-x-2">
        <div class="relative">
            <input type="text" name="search" value="{{ request('search') }}" placeholder="Cari nama/email..." class="pl-8 pr-3 py-2 bg-white text-xs rounded-xl border border-slate-200 focus:outline-none focus:border-amber-400">
            <i class="fa-solid fa-magnifying-glass absolute left-2.5 top-1/2 -translate-y-1/2 text-slate-400 text-xs"></i>
        </div>
        <button type="submit" class="px-3 py-2 bg-slate-900 text-white rounded-xl text-xs font-semibold">Cari</button>
    </form>
</div>

<div class="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
    <div class="overflow-x-auto">
        <table class="w-full text-left border-collapse text-xs">
            <thead>
                <tr class="bg-slate-50 border-b border-slate-100 text-slate-500 font-bold uppercase tracking-wider text-[10px]">
                    <th class="p-4">Nama Pelanggan</th>
                    <th class="p-4">Email</th>
                    <th class="p-4">Nomor HP</th>
                    <th class="p-4">Saldo ALMOVA Pay</th>
                    <th class="p-4">Total Order</th>
                    <th class="p-4">Terdaftar</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-slate-100">
                @forelse($customers as $cust)
                <tr class="hover:bg-slate-50/80 transition-colors">
                    <td class="p-4 font-bold text-slate-900 flex items-center space-x-3">
                        <div class="w-8 h-8 rounded-full bg-blue-100 text-blue-800 font-bold flex items-center justify-center text-xs">
                            {{ substr($cust->name, 0, 1) }}
                        </div>
                        <span>{{ $cust->name }}</span>
                    </td>
                    <td class="p-4 text-slate-600">{{ $cust->email }}</td>
                    <td class="p-4 text-slate-800 font-medium">{{ $cust->phone ?? '-' }}</td>
                    <td class="p-4 font-bold text-slate-900">Rp {{ number_format($cust->balance, 0, ',', '.') }}</td>
                    <td class="p-4">
                        <span class="px-2.5 py-1 rounded-full text-[10px] font-bold bg-amber-50 text-amber-800 border border-amber-200">
                            {{ $cust->trips_as_customer_count }} perjalanan
                        </span>
                    </td>
                    <td class="p-4 text-slate-400">{{ $cust->created_at->format('d M Y') }}</td>
                </tr>
                @empty
                <tr>
                    <td colspan="6" class="p-8 text-center text-slate-400 text-xs">Belum ada pelanggan terdaftar.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>

    <div class="p-4 border-t border-slate-100">
        {{ $customers->withQueryString()->links() }}
    </div>
</div>
@endsection

