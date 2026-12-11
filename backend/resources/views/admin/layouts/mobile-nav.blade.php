<!-- Mobile Header Bar -->
<div class="lg:hidden bg-almer-dark text-white px-4 py-3 flex items-center justify-between sticky top-0 z-50 border-b border-slate-800">
    <div class="flex items-center space-x-3">
        <button id="mobileMenuBtn" class="p-2 text-slate-300 hover:text-white focus:outline-none">
            <i class="fa-solid fa-bars text-xl"></i>
        </button>
        <div class="flex items-center space-x-2">
            <img src="{{ asset('almova.png') }}" alt="ALMOVA" class="w-7 h-7 object-contain rounded-lg">
            <span class="font-bold text-sm tracking-wider">ALMOVA</span>
        </div>
    </div>
    <div class="flex items-center space-x-3">
        <div class="relative">
            <i class="fa-regular fa-bell text-slate-300 text-lg"></i>
            <span class="absolute -top-1 -right-1 w-4 h-4 bg-red-500 text-white text-[10px] font-bold rounded-full flex items-center justify-center">3</span>
        </div>
        <div class="w-8 h-8 rounded-full bg-amber-200 text-amber-900 font-bold flex items-center justify-center text-xs">SA</div>
    </div>
</div>
