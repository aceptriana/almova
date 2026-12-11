<!-- Sidebar -->
<aside id="sidebar" class="fixed top-0 left-0 bottom-0 w-64 bg-dark-sidebar text-slate-300 z-50 transform -translate-x-full lg:translate-x-0 transition-transform duration-300 ease-in-out flex flex-col justify-between overflow-y-auto border-r border-slate-800/80">
    <div>
        <!-- Logo Section ALMOVA -->
        <div class="p-5 flex items-center space-x-3 border-b border-slate-800/60">
            <img src="{{ asset('almova.png') }}" alt="ALMOVA Logo" class="w-10 h-10 object-contain rounded-xl shadow-md">
            <div>
                <h1 class="font-extrabold text-white text-base tracking-wider leading-none">ALMOVA</h1>
                <span class="text-[10px] text-amber-500 font-semibold tracking-widest uppercase">ADMIN PANEL</span>
            </div>
        </div>

        <!-- Menu Navigation -->
        <div class="px-4 mt-5">
            <div class="text-[10px] font-bold text-slate-500 uppercase tracking-wider mb-2 px-3">Menu Utama</div>
            <nav class="space-y-1">
                <!-- Dashboard -->
                <a href="{{ route('admin.dashboard') }}" class="flex items-center justify-between px-3 py-2.5 rounded-xl text-xs font-semibold {{ request()->routeIs('admin.dashboard') ? 'bg-slate-800/90 text-amber-400 border-l-4 border-amber-500 shadow-sm' : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50' }} transition-all">
                    <div class="flex items-center space-x-3">
                        <i class="fa-solid fa-house text-sm w-4 text-center {{ request()->routeIs('admin.dashboard') ? 'text-amber-400' : '' }}"></i>
                        <span>Dashboard</span>
                    </div>
                </a>

                <!-- Perjalanan -->
                <a href="{{ route('admin.trips.index') }}" class="flex items-center justify-between px-3 py-2.5 rounded-xl text-xs font-medium {{ request()->routeIs('admin.trips.*') ? 'bg-slate-800/90 text-amber-400 border-l-4 border-amber-500' : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50' }} transition-all">
                    <div class="flex items-center space-x-3">
                        <i class="fa-solid fa-car text-sm w-4 text-center"></i>
                        <span>Perjalanan</span>
                    </div>
                    <i class="fa-solid fa-chevron-right text-[10px] text-slate-600"></i>
                </a>

                <!-- Driver -->
                <a href="{{ route('admin.drivers.index') }}" class="flex items-center justify-between px-3 py-2.5 rounded-xl text-xs font-medium {{ request()->routeIs('admin.drivers.*') ? 'bg-slate-800/90 text-amber-400 border-l-4 border-amber-500' : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50' }} transition-all">
                    <div class="flex items-center space-x-3">
                        <i class="fa-solid fa-id-card text-sm w-4 text-center"></i>
                        <span>Driver</span>
                    </div>
                    <i class="fa-solid fa-chevron-right text-[10px] text-slate-600"></i>
                </a>

                <!-- Pelanggan -->
                <a href="{{ route('admin.customers.index') }}" class="flex items-center justify-between px-3 py-2.5 rounded-xl text-xs font-medium {{ request()->routeIs('admin.customers.*') ? 'bg-slate-800/90 text-amber-400 border-l-4 border-amber-500' : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50' }} transition-all">
                    <div class="flex items-center space-x-3">
                        <i class="fa-solid fa-users text-sm w-4 text-center"></i>
                        <span>Pelanggan</span>
                    </div>
                    <i class="fa-solid fa-chevron-right text-[10px] text-slate-600"></i>
                </a>

                <!-- Transaksi -->
                <a href="{{ route('admin.transactions.index') }}" class="flex items-center justify-between px-3 py-2.5 rounded-xl text-xs font-medium {{ request()->routeIs('admin.transactions.*') ? 'bg-slate-800/90 text-amber-400 border-l-4 border-amber-500' : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50' }} transition-all">
                    <div class="flex items-center space-x-3">
                        <i class="fa-solid fa-wallet text-sm w-4 text-center"></i>
                        <span>Transaksi</span>
                    </div>
                    <i class="fa-solid fa-chevron-right text-[10px] text-slate-600"></i>
                </a>

                <!-- Promo & Voucher -->
                <a href="{{ route('admin.promos.index') }}" class="flex items-center justify-between px-3 py-2.5 rounded-xl text-xs font-medium {{ request()->routeIs('admin.promos.*') ? 'bg-slate-800/90 text-amber-400 border-l-4 border-amber-500' : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50' }} transition-all">
                    <div class="flex items-center space-x-3">
                        <i class="fa-solid fa-ticket text-sm w-4 text-center"></i>
                        <span>Promo & Voucher</span>
                    </div>
                    <i class="fa-solid fa-chevron-right text-[10px] text-slate-600"></i>
                </a>

                <!-- Pengaturan -->
                <a href="{{ route('admin.settings.index') }}" class="flex items-center justify-between px-3 py-2.5 rounded-xl text-xs font-medium {{ request()->routeIs('admin.settings.*') ? 'bg-slate-800/90 text-amber-400 border-l-4 border-amber-500' : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50' }} transition-all">
                    <div class="flex items-center space-x-3">
                        <i class="fa-solid fa-gear text-sm w-4 text-center"></i>
                        <span>Pengaturan</span>
                    </div>
                    <i class="fa-solid fa-chevron-right text-[10px] text-slate-600"></i>
                </a>
            </nav>
        </div>
    </div>

    <!-- Sidebar Bottom Area -->
    <div class="p-4 space-y-3">
        <!-- Promo Card -->
        <div class="relative overflow-hidden rounded-2xl bg-gradient-to-br from-slate-900 via-slate-800 to-amber-950/40 p-3.5 border border-amber-500/20 shadow-xl">
            <div class="flex items-center space-x-2 mb-1">
                <span class="text-[9px] font-black tracking-widest text-amber-400 uppercase bg-amber-500/10 px-2 py-0.5 rounded-md border border-amber-500/30">ALMOVA</span>
            </div>
            <h3 class="text-xs font-bold text-white">ALMOVA PLATFORM</h3>
            <p class="text-[10px] text-slate-400 mb-3">Ride Beyond · Mobilitas Eksekutif</p>
            <a href="{{ url('/api/services') }}" target="_blank" class="w-full bg-gold-gradient text-slate-950 hover:bg-amber-400 text-xs font-bold py-2 px-3 rounded-xl transition-all duration-200 flex items-center justify-center space-x-1 shadow-md shadow-amber-500/20 active:scale-95">
                <span>Cek API Docs</span>
                <i class="fa-solid fa-arrow-right text-[10px]"></i>
            </a>
        </div>

        <!-- Footer Links & Weather -->
        <div class="pt-2 border-t border-slate-800/80 space-y-2">
            <div class="flex items-center justify-between px-2 py-1.5 rounded-lg bg-slate-900/50 text-xs text-slate-400">
                <div class="flex items-center space-x-2">
                    <i class="fa-solid fa-sun text-amber-400 text-sm"></i>
                    <span class="font-medium text-slate-200">28°C</span>
                </div>
                <span class="text-[10px] text-slate-400">Jakarta, ID</span>
            </div>
        </div>
    </div>
</aside>
