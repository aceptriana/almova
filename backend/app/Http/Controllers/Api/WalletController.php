<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AppNotification;
use App\Models\WalletTransaction;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class WalletController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->attributes->get('auth_user');

        $transactions = WalletTransaction::where('user_id', $user->id)
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => [
                'balance' => (float) $user->balance,
                'transactions' => $transactions,
            ],
        ]);
    }

    public function topUp(Request $request)
    {
        $authUser = $request->attributes->get('auth_user');

        $request->validate([
            'amount' => 'required|numeric|min:10000|max:10000000', // Batasi max topup 10jt anti-manipulasi
            'payment_method' => 'required|string|in:QRIS Instan,Transfer Bank (BCA),Transfer Bank (Mandiri)',
        ]);

        $amount = (float) $request->amount;
        $paymentMethod = $request->payment_method;

        $transaction = DB::transaction(function () use ($authUser, $amount, $paymentMethod) {
            $user = $authUser->lockForUpdate()->find($authUser->id);
            $user->increment('balance', $amount);

            $tx = WalletTransaction::create([
                'user_id' => $user->id,
                'label' => 'Top Up ALMOVA Pay',
                'amount' => $amount,
                'type' => 'credit',
                'time_label' => 'Hari ini · ' . date('H.i'),
            ]);

            AppNotification::create([
                'user_id' => $user->id,
                'title' => 'Top Up Berhasil',
                'description' => 'Saldo ALMOVA Pay sebesar Rp ' . number_format($amount, 0, ',', '.') . ' telah berhasil ditambahkan.',
                'icon' => 'account_balance_wallet_rounded',
                'target_tab_index' => 3,
                'is_read' => false,
            ]);

            return $tx;
        });

        // Refresh balance terbaru
        $freshUser = $authUser->fresh();

        return response()->json([
            'success' => true,
            'message' => 'Isi ulang saldo berhasil',
            'data' => [
                'balance' => (float) $freshUser->balance,
                'transaction' => $transaction,
            ],
        ]);
    }
}
