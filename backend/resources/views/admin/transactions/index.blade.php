@extends('admin.layouts.app')

@section('title', 'Transaksi Keuangan - ALMER CAR Admin Panel')

@section('content')
<div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
    <div>
        <h2 class="text-2xl font-extrabold text-slate-900 tracking-tight">Transaksi Dompet & Pembayaran</h2>
        <p class="text-xs text-slate-500 mt-0.5">Catatan mutasi saldo ALMOVA Pay, top up, dan komisi mitra.</p>
    </div>

    <form method="GET" action="{{ route('admin.transactions.index') }}" class="flex items-center space-x-2">
        <select name="type" onchange="this.form.submit()" class="px-3 py-2 bg-white text-xs font-semibold rounded-xl border border-slate-200 text-slate-700 focus:outline-none">
            <option value="all" {{ request('type') == 'all' ? 'selected' : '' }}>Semua Tipe</option>
            <option value="credit" {{ request('type') == 'credit' ? 'selected' : '' }}>Kredit (Masuk)</option>
            <option value="debit" {{ request('type') == 'debit' ? 'selected' : '' }}>Debit (Keluar)</option>
        </select>
    </form>
</div>

<div class="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
    <div class="overflow-x-auto">
        <table class="w-full text-left border-collapse text-xs">
            <thead>
                <tr class="bg-slate-50 border-b border-slate-100 text-slate-500 font-bold uppercase tracking-wider text-[10px]">
                    <th class="p-4">Pengguna</th>
                    <th class="p-4">Deskripsi Transaksi</th>
                    <th class="p-4">Nominal</th>
                    <th class="p-4">Tipe Mutasi</th>
                    <th class="p-4">Waktu</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-slate-100">
                @forelse($transactions as $tx)
                <tr class="hover:bg-slate-50/80 transition-colors">
                    <td class="p-4 font-bold text-slate-800">
                        <div>{{ $tx->user?->name ?? 'User #' . $tx->user_id }}</div>
                        <div class="text-[10px] text-slate-400 font-normal">{{ $tx->user?->role }}</div>
                    </td>
                    <td class="p-4 font-medium text-slate-700">{{ $tx->label }}</td>
                    <td class="p-4 font-extrabold {{ $tx->type == 'credit' ? 'text-emerald-600' : 'text-slate-900' }}">
                        {{ $tx->amount > 0 ? '+' : '' }}Rp {{ number_format(abs($tx->amount), 0, ',', '.') }}
                    </td>
                    <td class="p-4">
                        @if($tx->type == 'credit')
                            <span class="px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-emerald-100 text-emerald-800">Kredit (Masuk)</span>
                        @else
                            <span class="px-2.5 py-0.5 rounded-full text-[10px] font-bold bg-slate-100 text-slate-700">Debit (Keluar)</span>
                        @endif
                    </td>
                    <td class="p-4 text-slate-400">{{ $tx->created_at->format('d M Y, H:i') }}</td>
                </tr>
                @empty
                <tr>
                    <td colspan="5" class="p-8 text-center text-slate-400 text-xs">Belum ada data transaksi.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>

    <div class="p-4 border-t border-slate-100">
        {{ $transactions->withQueryString()->links() }}
    </div>
</div>
@endsection

