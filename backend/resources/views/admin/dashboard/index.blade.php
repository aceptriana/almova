@extends('admin.layouts.app')

@section('title', 'Dashboard - ALMER CAR Admin Panel')

@section('content')
<!-- Dashboard Welcome & Action Bar -->
<div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
    <div>
        <div class="inline-flex items-center space-x-1.5 px-3 py-1 rounded-full bg-amber-100/80 text-amber-800 text-xs font-semibold mb-1.5 border border-amber-200/50">
            <span>Selamat datang, Super Admin</span>
            <span>👋</span>
        </div>
        <h2 class="text-2xl sm:text-3xl font-extrabold text-slate-900 tracking-tight">Dashboard</h2>
        <p class="text-xs sm:text-sm text-slate-500 mt-0.5">Pantau performa operasional dan aktivitas platform ALMOVA secara real-time.</p>
    </div>

    <!-- Action Controls -->
    <div class="flex items-center space-x-3 self-start sm:self-auto">
        <div class="flex items-center space-x-2 px-3.5 py-2.5 bg-white text-slate-700 rounded-xl border border-slate-200 shadow-sm text-xs font-semibold">
            <i class="fa-regular fa-calendar text-slate-500"></i>
            <span>{{ date('d M Y') }}</span>
        </div>

        <a href="{{ route('admin.trips.index') }}" class="flex items-center space-x-2 px-4 py-2.5 bg-gold-gradient text-slate-950 font-bold rounded-xl shadow-md shadow-amber-500/20 hover:brightness-105 active:scale-95 text-xs transition-all">
            <i class="fa-solid fa-car text-xs"></i>
            <span>Kelola Perjalanan</span>
        </a>
    </div>
</div>

<!-- Top 4 Summary Cards Grid -->
<div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">

    <!-- Metric 1: Total Perjalanan -->
    <div class="bg-white p-5 rounded-2xl border border-slate-100 shadow-sm hover:shadow-md transition-shadow relative overflow-hidden flex flex-col justify-between">
        <div>
            <div class="flex items-center space-x-3 mb-3">
                <div class="w-10 h-10 rounded-xl bg-amber-100 text-amber-600 flex items-center justify-center text-lg font-bold">
                    <i class="fa-solid fa-car-side"></i>
                </div>
                <span class="text-xs font-semibold text-slate-500">Total Perjalanan</span>
            </div>
            <div class="text-2xl font-extrabold text-slate-900 tracking-tight">{{ number_format($totalTrips, 0, ',', '.') }}</div>
            <div class="flex items-center space-x-1 mt-1 text-[11px] text-emerald-600 font-semibold">
                <i class="fa-solid fa-arrow-up"></i>
                <span>Real-time</span>
                <span class="text-slate-400 font-normal">dari aplikasi</span>
            </div>
        </div>
        <div class="h-10 mt-3">
            <canvas id="sparkline1"></canvas>
        </div>
    </div>

    <!-- Metric 2: Pendapatan Platform -->
    <div class="bg-white p-5 rounded-2xl border border-slate-100 shadow-sm hover:shadow-md transition-shadow relative overflow-hidden flex flex-col justify-between">
        <div>
            <div class="flex items-center space-x-3 mb-3">
                <div class="w-10 h-10 rounded-xl bg-blue-100 text-blue-600 flex items-center justify-center text-lg font-bold">
                    <i class="fa-solid fa-wallet"></i>
                </div>
                <span class="text-xs font-semibold text-slate-500">Pendapatan Platform</span>
            </div>
            <div class="text-2xl font-extrabold text-slate-900 tracking-tight">Rp {{ number_format($totalRevenue, 0, ',', '.') }}</div>
            <div class="flex items-center space-x-1 mt-1 text-[11px] text-emerald-600 font-semibold">
                <i class="fa-solid fa-arrow-up"></i>
                <span>Terverifikasi</span>
                <span class="text-slate-400 font-normal">sukses selesai</span>
            </div>
        </div>
        <div class="h-10 mt-3">
            <canvas id="sparkline2"></canvas>
        </div>
    </div>

    <!-- Metric 3: Driver Online -->
    <div class="bg-white p-5 rounded-2xl border border-slate-100 shadow-sm hover:shadow-md transition-shadow relative overflow-hidden flex flex-col justify-between">
        <div>
            <div class="flex items-center space-x-3 mb-3">
                <div class="w-10 h-10 rounded-xl bg-emerald-100 text-emerald-600 flex items-center justify-center text-lg font-bold">
                    <i class="fa-solid fa-user-check"></i>
                </div>
                <span class="text-xs font-semibold text-slate-500">Driver Online</span>
            </div>
            <div class="text-2xl font-extrabold text-slate-900 tracking-tight">{{ $activeDrivers }}</div>
            <div class="flex items-center space-x-1 mt-1 text-[11px] text-emerald-600 font-semibold">
                <i class="fa-solid fa-circle-check"></i>
                <span>Aktif</span>
                <span class="text-slate-400 font-normal">dari {{ $totalDrivers }} mitra driver</span>
            </div>
        </div>
        <div class="h-10 mt-3">
            <canvas id="sparkline3"></canvas>
        </div>
    </div>

    <!-- Metric 4: Total Pelanggan -->
    <div class="bg-white p-5 rounded-2xl border border-slate-100 shadow-sm hover:shadow-md transition-shadow relative overflow-hidden flex flex-col justify-between">
        <div>
            <div class="flex items-center space-x-3 mb-3">
                <div class="w-10 h-10 rounded-xl bg-purple-100 text-purple-600 flex items-center justify-center text-lg font-bold">
                    <i class="fa-solid fa-users"></i>
                </div>
                <span class="text-xs font-semibold text-slate-500">Total Pelanggan</span>
            </div>
            <div class="text-2xl font-extrabold text-slate-900 tracking-tight">{{ number_format($totalCustomers, 0, ',', '.') }}</div>
            <div class="flex items-center space-x-1 mt-1 text-[11px] text-emerald-600 font-semibold">
                <i class="fa-solid fa-users"></i>
                <span>Terdaftar</span>
                <span class="text-slate-400 font-normal">di sistem</span>
            </div>
        </div>
        <div class="h-10 mt-3">
            <canvas id="sparkline4"></canvas>
        </div>
    </div>

</div>

<!-- Middle Section: Revenue Chart & Service Distribution -->
<div class="grid grid-cols-1 lg:grid-cols-3 gap-6">

    <!-- Left 2 Cols: Revenue Statistics Area Chart -->
    <div class="lg:col-span-2 bg-white p-5 sm:p-6 rounded-2xl border border-slate-100 shadow-sm flex flex-col justify-between">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-4">
            <div>
                <div class="flex items-center space-x-2">
                    <div class="w-7 h-7 rounded-lg bg-amber-100 text-amber-600 flex items-center justify-center text-xs">
                        <i class="fa-solid fa-chart-column"></i>
                    </div>
                    <h3 class="font-bold text-slate-900 text-base">Statistik Pendapatan</h3>
                </div>
                <p class="text-xs text-slate-500 mt-0.5">Tren omzet perjalanan mingguan</p>
            </div>

            <div class="flex items-center space-x-1 bg-slate-100 p-1 rounded-xl text-xs font-semibold self-start sm:self-auto">
                <button class="px-3 py-1.5 rounded-lg bg-slate-900 text-white shadow-sm transition-all">7 Hari</button>
                <button class="px-3 py-1.5 rounded-lg text-slate-600 hover:text-slate-900 transition-all">30 Hari</button>
                <button class="px-3 py-1.5 rounded-lg text-slate-600 hover:text-slate-900 transition-all">90 Hari</button>
            </div>
        </div>

        <div class="flex items-baseline space-x-3 mb-4">
            <span class="text-slate-500 text-xs">Total Pendapatan Terakumulasi</span>
            <div class="text-2xl font-extrabold text-slate-900">Rp {{ number_format($totalRevenue, 0, ',', '.') }}</div>
            <span class="text-xs font-bold text-emerald-600 bg-emerald-50 px-2 py-0.5 rounded-md border border-emerald-200/60">+100% Real</span>
        </div>

        <div class="w-full h-64 sm:h-72">
            <canvas id="revenueChart"></canvas>
        </div>
    </div>

    <!-- Right 1 Col: Service Distribution Donut Chart -->
    <div class="bg-white p-5 sm:p-6 rounded-2xl border border-slate-100 shadow-sm flex flex-col justify-between">
        <div>
            <div class="flex items-center space-x-2 mb-1">
                <div class="w-7 h-7 rounded-lg bg-amber-100 text-amber-600 flex items-center justify-center text-xs">
                    <i class="fa-solid fa-pie-chart"></i>
                </div>
                <h3 class="font-bold text-slate-900 text-base">Distribusi Layanan</h3>
            </div>
            <p class="text-xs text-slate-500 mb-4">Komposisi armada yang dipesan</p>

            <div class="relative w-48 h-48 mx-auto my-2 flex items-center justify-center">
                <canvas id="distributionChart"></canvas>
                <div class="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
                    <span class="text-xl font-extrabold text-slate-900 leading-tight">{{ $totalTrips }}</span>
                    <span class="text-[11px] text-slate-400 font-medium">Total Pesanan</span>
                </div>
            </div>
        </div>

        <div class="space-y-2.5 mt-4 pt-4 border-t border-slate-100">
            <div class="flex items-center justify-between text-xs">
                <div class="flex items-center space-x-2">
                    <span class="w-3 h-3 rounded-full bg-amber-500"></span>
                    <span class="font-semibold text-slate-700">Car Regular</span>
                </div>
                <span class="font-extrabold text-slate-900">{{ $regularCount }}</span>
            </div>
            <div class="flex items-center justify-between text-xs">
                <div class="flex items-center space-x-2">
                    <span class="w-3 h-3 rounded-full bg-slate-900"></span>
                    <span class="font-semibold text-slate-700">Car Premium</span>
                </div>
                <span class="font-extrabold text-slate-900">{{ $premiumCount }}</span>
            </div>
            <div class="flex items-center justify-between text-xs">
                <div class="flex items-center space-x-2">
                    <span class="w-3 h-3 rounded-full bg-blue-400"></span>
                    <span class="font-semibold text-slate-700">Car Electric</span>
                </div>
                <span class="font-extrabold text-slate-900">{{ $electricCount }}</span>
            </div>
        </div>
    </div>

</div>

<!-- Bottom Section: Area Operasional Map & Recent Activities -->
<div class="grid grid-cols-1 lg:grid-cols-3 gap-6">

    <!-- Left 2 Cols: Area Operasional Visual Map -->
    <div class="lg:col-span-2 bg-white p-5 sm:p-6 rounded-2xl border border-slate-100 shadow-sm">
        <div class="flex items-center justify-between mb-4">
            <div class="flex items-center space-x-2">
                <div class="w-7 h-7 rounded-lg bg-amber-100 text-amber-600 flex items-center justify-center text-xs">
                    <i class="fa-solid fa-location-dot"></i>
                </div>
                <div>
                    <h3 class="font-bold text-slate-900 text-base">Area Operasional</h3>
                    <p class="text-xs text-slate-500">Peta sebaran perjalanan armada ALMOVA Jakarta</p>
                </div>
            </div>

            <div class="relative">
                <span class="px-3 py-1.5 bg-slate-100 text-slate-700 text-xs font-semibold rounded-xl">
                    DKI Jakarta
                </span>
            </div>
        </div>

        <div class="relative w-full h-56 sm:h-64 rounded-xl overflow-hidden bg-slate-950 border border-slate-800">
            <div class="absolute inset-0 opacity-20" style="background-image: radial-gradient(#F59E0B 1px, transparent 1px); background-size: 20px 20px;"></div>
            <svg class="absolute inset-0 w-full h-full opacity-30 stroke-slate-600" fill="none">
                <path d="M-50,100 Q150,50 350,180 T800,120" stroke-width="3"/>
                <path d="M100,-20 Q200,150 450,300" stroke-width="2"/>
                <path d="M300,-10 Q320,120 700,280" stroke-width="2"/>
            </svg>

            <!-- Map Hotspot Pins -->
            <div class="absolute top-1/2 left-3/4 -translate-x-1/2 -translate-y-1/2 flex items-center space-x-2">
                <div class="relative">
                    <div class="w-4 h-4 rounded-full bg-amber-500 pulse-gold"></div>
                    <div class="w-2 h-2 rounded-full bg-white absolute top-1 left-1"></div>
                </div>
                <div class="bg-slate-900/90 backdrop-blur-md border border-slate-700 px-3 py-1.5 rounded-xl text-white shadow-xl">
                    <div class="text-[11px] font-bold">Jakarta Pusat (SCBD)</div>
                    <div class="text-[10px] text-amber-400 font-medium">Area Terpadat</div>
                </div>
            </div>

            <div class="absolute top-1/3 left-1/4">
                <div class="w-7 h-7 rounded-full bg-amber-500/20 border border-amber-500 flex items-center justify-center text-amber-400 text-xs">
                    <i class="fa-solid fa-location-dot"></i>
                </div>
            </div>

            <div class="absolute bottom-1/4 left-1/2">
                <div class="w-7 h-7 rounded-full bg-amber-500/20 border border-amber-500 flex items-center justify-center text-amber-400 text-xs">
                    <i class="fa-solid fa-location-dot"></i>
                </div>
            </div>
        </div>
    </div>

    <!-- Right 1 Col: Recent Activities List -->
    <div class="bg-white p-5 sm:p-6 rounded-2xl border border-slate-100 shadow-sm flex flex-col justify-between">
        <div>
            <div class="flex items-center justify-between mb-4">
                <div class="flex items-center space-x-2">
                    <div class="w-7 h-7 rounded-lg bg-amber-100 text-amber-600 flex items-center justify-center text-xs">
                        <i class="fa-solid fa-bolt"></i>
                    </div>
                    <div>
                        <h3 class="font-bold text-slate-900 text-base">Aktivitas Terbaru</h3>
                        <p class="text-xs text-slate-500">Perjalanan real-time di sistem</p>
                    </div>
                </div>
                <a href="{{ route('admin.trips.index') }}" class="text-xs font-bold text-amber-600 hover:text-amber-700 flex items-center space-x-1 transition-colors">
                    <span>Lihat Semua</span>
                    <i class="fa-solid fa-arrow-right text-[10px]"></i>
                </a>
            </div>

            <div class="space-y-3.5">
                @forelse($recentTrips as $rtrip)
                    <div class="flex items-center justify-between p-2.5 rounded-xl hover:bg-slate-50 transition-colors">
                        <div class="flex items-center space-x-3">
                            <div class="w-9 h-9 rounded-xl bg-amber-100 text-amber-700 flex items-center justify-center text-xs flex-shrink-0">
                                <i class="fa-solid fa-car"></i>
                            </div>
                            <div class="overflow-hidden">
                                <h4 class="text-xs font-bold text-slate-800 truncate">{{ $rtrip->trip_code }} · {{ $rtrip->status }}</h4>
                                <p class="text-[11px] text-slate-400 truncate">{{ $rtrip->customer?->name ?? 'Pelanggan' }} -> {{ $rtrip->driver_name }}</p>
                            </div>
                        </div>
                        <span class="text-[10px] text-slate-400 font-medium whitespace-nowrap">{{ $rtrip->created_at->diffForHumans() }}</span>
                    </div>
                @empty
                    <div class="text-center py-6 text-xs text-slate-400">Belum ada aktivitas perjalanan.</div>
                @endforelse
            </div>
        </div>
    </div>

</div>
@endsection

@push('scripts')
<script>
    function createSparkline(canvasId, lineColor, fillColor, dataPoints) {
        const el = document.getElementById(canvasId);
        if (!el) return;
        const ctx = el.getContext('2d');
        const gradient = ctx.createLinearGradient(0, 0, 0, 40);
        gradient.addColorStop(0, fillColor);
        gradient.addColorStop(1, 'rgba(255, 255, 255, 0)');

        new Chart(ctx, {
            type: 'line',
            data: {
                labels: dataPoints.map((_, i) => i),
                datasets: [{
                    data: dataPoints,
                    borderColor: lineColor,
                    borderWidth: 2,
                    fill: true,
                    backgroundColor: gradient,
                    tension: 0.4,
                    pointRadius: 0
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false }, tooltip: { enabled: false } },
                scales: { x: { display: false }, y: { display: false } }
            }
        });
    }

    window.addEventListener('DOMContentLoaded', () => {
        createSparkline('sparkline1', '#F59E0B', 'rgba(245, 158, 11, 0.25)', [12, 15, 14, 18, 17, 22, 25]);
        createSparkline('sparkline2', '#3B82F6', 'rgba(59, 130, 246, 0.25)', [10, 18, 14, 20, 22, 21, 28]);
        createSparkline('sparkline3', '#10B981', 'rgba(16, 185, 129, 0.25)', [8, 12, 15, 11, 17, 19, 22]);
        createSparkline('sparkline4', '#A855F7', 'rgba(168, 85, 247, 0.25)', [15, 13, 18, 20, 19, 26, 30]);

        // Main Revenue Area Chart
        const revEl = document.getElementById('revenueChart');
        if (revEl) {
            const revCtx = revEl.getContext('2d');
            const revGradient = revCtx.createLinearGradient(0, 0, 0, 250);
            revGradient.addColorStop(0, 'rgba(245, 158, 11, 0.35)');
            revGradient.addColorStop(1, 'rgba(245, 158, 11, 0.0)');

            new Chart(revCtx, {
                type: 'line',
                data: {
                    labels: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
                    datasets: [{
                        label: 'Pendapatan',
                        data: [2.5, 4.2, 3.8, 6.5, 8.2, 12.5, {{ max(1, round($totalRevenue / 1000000, 2)) }}],
                        borderColor: '#D97706',
                        borderWidth: 3.5,
                        backgroundColor: revGradient,
                        fill: true,
                        tension: 0.45,
                        pointBackgroundColor: '#F59E0B',
                        pointBorderColor: '#FFFFFF',
                        pointBorderWidth: 2,
                        pointRadius: [0, 4, 4, 4, 4, 0, 6],
                        pointHoverRadius: 7
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                    },
                    scales: {
                        x: { grid: { display: false }, ticks: { font: { family: 'Plus Jakarta Sans', size: 11 }, color: '#94A3B8' } },
                        y: {
                            grid: { color: 'rgba(226, 232, 240, 0.6)', borderDash: [4, 4] },
                            ticks: {
                                font: { family: 'Plus Jakarta Sans', size: 10 },
                                color: '#94A3B8',
                                callback: function(value) { return value + ' jt'; }
                            }
                        }
                    }
                }
            });
        }

        // Service Distribution Doughnut Chart
        const distEl = document.getElementById('distributionChart');
        if (distEl) {
            const distCtx = distEl.getContext('2d');
            new Chart(distCtx, {
                type: 'doughnut',
                data: {
                    labels: ['Car Regular', 'Car Premium', 'Car Electric'],
                    datasets: [{
                        data: [{{ max(1, $regularCount) }}, {{ max(1, $premiumCount) }}, {{ max(1, $electricCount) }}],
                        backgroundColor: ['#F59E0B', '#0F172A', '#38BDF8'],
                        borderWidth: 4,
                        borderColor: '#FFFFFF',
                        hoverOffset: 4
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    cutout: '75%',
                    plugins: { legend: { display: false } }
                }
            });
        }
    });
</script>
@endpush

