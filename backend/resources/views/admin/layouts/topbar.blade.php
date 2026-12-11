<!-- Top Navigation Bar (Desktop) -->
<header class="hidden lg:flex items-center justify-between px-8 py-4 bg-white/70 backdrop-blur-md sticky top-0 z-30 border-b border-slate-200/60">
    <!-- Search Bar -->
    <div class="relative w-96">
        <i class="fa-solid fa-magnifying-glass absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400 text-sm"></i>
        <input type="text" placeholder="Cari menu, perjalanan, atau pelanggan..." class="w-full pl-10 pr-4 py-2 bg-slate-100/80 hover:bg-slate-100 focus:bg-white text-xs font-medium text-slate-700 placeholder-slate-400 rounded-xl border border-transparent focus:border-amber-400 focus:outline-none transition-all">
    </div>

    <!-- Right User / Notification Controls -->
    <div class="flex items-center space-x-4">
        <button class="relative p-2.5 rounded-xl bg-slate-100/80 hover:bg-slate-200/70 text-slate-600 transition-all focus:outline-none">
            <i class="fa-regular fa-bell text-base"></i>
            <span class="absolute top-1.5 right-1.5 w-4 h-4 bg-red-500 text-white text-[9px] font-bold rounded-full flex items-center justify-center border-2 border-white">3</span>
        </button>

        <div class="flex items-center space-x-3 pl-2 border-l border-slate-200">
            <div class="w-9 h-9 rounded-full bg-amber-200 text-amber-900 font-bold flex items-center justify-center text-xs shadow-sm">
                SA
            </div>
            <div class="flex items-center space-x-1 cursor-pointer">
                <span class="text-xs font-bold text-slate-800">Super Admin</span>
                <i class="fa-solid fa-chevron-down text-[10px] text-slate-400"></i>
            </div>
        </div>
    </div>
</header>

