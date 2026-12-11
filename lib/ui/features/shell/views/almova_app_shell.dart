import 'package:flutter/material.dart';
import '../../../core/theme/almova_theme.dart';
import '../../../core/widgets/almova_logo.dart';
import '../../../core/widgets/jakarta_map_card.dart';
import '../../auth/views/welcome_split_and_auth_view.dart';
import '../../customer/views/active_trip_live_map_page.dart';
import '../../customer/views/customer_booking_view.dart';
import '../../customer/views/customer_home_view.dart';
import '../../driver/views/driver_dashboard_view.dart';
import '../../driver/views/driver_earnings_view.dart';
import '../../history/views/trip_history_view.dart';
import '../../profile/views/profile_settings_view.dart';
import '../view_models/almova_view_model.dart';

/// Kerangka Utama (App Shell) Aplikasi Android Flutter ALMOVA.
///
/// Mengatur alur:
/// 1. `WelcomeSplitView` (Split Screen Awal Customer & Driver)
/// 2. `AuthLoginRegisterView` (Login & Daftar Akun)
/// 3. Dashboard Terautentikasi (Dashboard Customer vs Dashboard Driver yang berbeda)
class AlmovaAppShell extends StatelessWidget {
  const AlmovaAppShell({
    super.key,
    required this.viewModel,
  });

  final AlmovaViewModel viewModel;

  void _showToast(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AlmovaColors.midnightNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: AlmovaColors.champagneGold.withValues(alpha: 0.5),
          ),
        ),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: AlmovaColors.champagneGold,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        // 1. Layar Login & Daftar Akun (Langsung tanpa Split Screen)
        if (viewModel.stage != AppNavigationStage.authenticatedDashboard) {
          return AuthLoginRegisterView(viewModel: viewModel);
        }

        // 2. Layar Dashboard Utama (Berbeda antara Customer vs Driver)
        final isDriver = viewModel.currentRole.isDriver;
        return Theme(
          data: isDriver ? AlmovaTheme.darkTheme() : AlmovaTheme.lightTheme(),
          child: Builder(
            builder: (themedCtx) {
              return Scaffold(
                body: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Scaffold(
                      appBar: PreferredSize(
                        preferredSize: const Size.fromHeight(72),
                        child: _buildDashboardHeader(themedCtx, isDriver),
                      ),
                      body: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: _buildCurrentTabBody(themedCtx, isDriver),
                      ),
                      bottomNavigationBar: _buildBottomNav(isDriver),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDashboardHeader(BuildContext context, bool isDriver) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.of(context).padding.top + 10,
        18,
        10,
      ),
      decoration: BoxDecoration(
        color: isDriver ? AlmovaColors.midnightNavy : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDriver ? Colors.white10 : AlmovaColors.lightBorder,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () => viewModel.selectTab(0),
            borderRadius: BorderRadius.circular(12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const AlmovaBrandLogo(size: 36),
                const SizedBox(width: 10),
                Text(
                  'ALMOVA',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                    height: 1.0,
                    color: isDriver
                        ? Colors.white
                        : AlmovaColors.midnightNavy,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => _showWalletModal(context),
                icon: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                ),
                tooltip: 'Dompet ALMOVA',
                visualDensity: VisualDensity.compact,
              ),
              Stack(
                children: [
                  IconButton(
                    onPressed: () => _showNotificationsModal(context),
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      size: 21,
                    ),
                    tooltip: 'Notifikasi',
                    visualDensity: VisualDensity.compact,
                  ),
                  if (!viewModel.notificationsRead)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AlmovaColors.champagneGold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTabBody(BuildContext context, bool isDriver) {
    final tab = viewModel.selectedTabIndex;

    switch (tab) {
      case 0:
        if (isDriver) {
          return DriverDashboardView(
            key: const ValueKey('driver_home'),
            viewModel: viewModel,
            onOpenWalletSheet: () => _showWalletModal(context),
            onOpenActiveTripSheet: () => _showActiveTripModal(context),
            onShowToast: (msg) => _showToast(context, msg),
          );
        }
        return CustomerHomeView(
          key: const ValueKey('customer_home'),
          viewModel: viewModel,
          onOpenWalletSheet: () => _showWalletModal(context),
          onOpenPromoSheet: () => _showPromoModal(context),
          onOpenActiveTripSheet: () => _showActiveTripModal(context),
        );

      case 1:
        if (isDriver) {
          return DriverEarningsView(
            key: const ValueKey('driver_earnings'),
            viewModel: viewModel,
            onOpenWalletSheet: () => _showWalletModal(context),
          );
        }
        return CustomerBookingView(
          key: const ValueKey('customer_booking'),
          viewModel: viewModel,
          onOpenPromoSheet: () => _showPromoModal(context),
          onOpenActiveTripSheet: () => _showActiveTripModal(context),
          onShowToast: (msg) => _showToast(context, msg),
        );

      case 2:
        return TripHistoryView(
          key: const ValueKey('trip_history'),
          viewModel: viewModel,
        );

      case 3:
      default:
        return ProfileSettingsView(
          key: const ValueKey('profile_view'),
          viewModel: viewModel,
          onOpenWalletSheet: () => _showWalletModal(context),
          onShowToast: (msg) => _showToast(context, msg),
        );
    }
  }

  Widget _buildBottomNav(bool isDriver) {
    return NavigationBar(
      selectedIndex: viewModel.selectedTabIndex,
      onDestinationSelected: viewModel.selectTab,
      backgroundColor: isDriver ? AlmovaColors.midnightNavy : Colors.white,
      indicatorColor: AlmovaColors.champagneGold.withValues(alpha: 0.22),
      height: 66,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined, size: 21),
          selectedIcon: const Icon(Icons.home_rounded, size: 21),
          label: isDriver ? 'Order Radar' : 'Beranda',
        ),
        NavigationDestination(
          icon: Icon(
            isDriver
                ? Icons.bar_chart_outlined
                : Icons.directions_car_outlined,
            size: 21,
          ),
          selectedIcon: Icon(
            isDriver
                ? Icons.bar_chart_rounded
                : Icons.directions_car_filled_rounded,
            size: 21,
          ),
          label: isDriver ? 'Pendapatan' : 'Pesan',
        ),
        const NavigationDestination(
          icon: Icon(Icons.history_rounded, size: 21),
          selectedIcon: Icon(Icons.history_toggle_off_rounded, size: 21),
          label: 'Riwayat',
        ),
        const NavigationDestination(
          icon: Icon(Icons.person_outline_rounded, size: 21),
          selectedIcon: Icon(Icons.person_rounded, size: 21),
          label: 'Profil',
        ),
      ],
    );
  }

  // MODAL: ALMOVA PAY WALLET & TRANSAKSI
  void _showWalletModal(BuildContext context) {
    final isDriver = viewModel.currentRole.isDriver;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDriver ? AlmovaColors.navySurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return ListenableBuilder(
          listenable: viewModel,
          builder: (sheetCtx, _) {
            final txs = viewModel.activeRoleTransactions;
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AlmovaColors.navyLuxuryGradient,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AlmovaColors.champagneGold.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isDriver ? 'Saldo Dompet Mitra' : 'Saldo ALMOVA Pay',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AlmovaFormatters.idr(viewModel.activeRoleBalance),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: AlmovaColors.champagneGold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'PT ALFATIH MERIDIAN GROUP · TRANSPARAN & AMAN',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: AlmovaColors.slateLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: AlmovaGoldButton(
                          label: isDriver
                              ? 'Tarik Dana ke Bank (Rp 150rb)'
                              : 'Top Up +Rp 150.000',
                          icon: isDriver
                              ? Icons.account_balance_rounded
                              : Icons.add_card_rounded,
                          onPressed: () {
                            final err = viewModel.processWalletMutation(
                              amount: 150000,
                              isTopUp: !isDriver,
                            );
                            if (err != null) {
                              _showToast(context, err);
                            } else {
                              _showToast(
                                context,
                                isDriver
                                    ? 'Penarikan dana berhasil diproses.'
                                    : 'Top Up Rp 150.000 berhasil ditambahkan.',
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Mutasi Transaksi Terkini',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  ...txs.take(4).map((t) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: CircleAvatar(
                        backgroundColor: t.isCredit
                            ? AlmovaColors.emeraldSuccess.withValues(alpha: 0.15)
                            : AlmovaColors.champagneGold.withValues(alpha: 0.15),
                        child: Icon(
                          t.isCredit
                              ? Icons.south_west_rounded
                              : Icons.north_east_rounded,
                          size: 16,
                          color: t.isCredit
                              ? AlmovaColors.emeraldSuccess
                              : AlmovaColors.goldDark,
                        ),
                      ),
                      title: Text(
                        t.label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        t.timeLabel,
                        style: const TextStyle(fontSize: 10),
                      ),
                      trailing: Text(
                        '${t.isCredit ? '+' : '-'} ${AlmovaFormatters.idr(t.amount.abs())}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: t.isCredit
                              ? AlmovaColors.emeraldSuccess
                              : AlmovaColors.goldDark,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // MODAL: VOUCHER RETENSI & PROMO
  void _showPromoModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Voucher Perjalanan ALMOVA',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AlmovaColors.midnightNavy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Gunakan kode promo resmi untuk mendapatkan potongan 20% (maks. Rp20.000) di seluruh layanan Jakarta:',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AlmovaColors.slateMuted,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AlmovaColors.champagneGold),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KODE VOUCHER RESMI',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: AlmovaColors.goldDark,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'RIDEBEYOND',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            color: AlmovaColors.midnightNavy,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Hemat 20% · Regular, Premium & Electric',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AlmovaColors.slateMuted,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        viewModel.applyPromoCode('RIDEBEYOND');
                        Navigator.pop(ctx);
                        viewModel.selectTab(1);
                        _showToast(
                          context,
                          'Voucher RIDEBEYOND (-20%) berhasil dipasang.',
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AlmovaColors.midnightNavy,
                        foregroundColor: AlmovaColors.champagneGold,
                      ),
                      child: Text(
                        viewModel.activePromoCode == 'RIDEBEYOND'
                            ? 'Terpasang ✓'
                            : 'Gunakan',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // FULL PAGE MONITORING PERJALANAN AKTIF (REAL OPENSTREETMAP + ESTIMASI LOKASI DRIVER KE JEMPUT)
  void _showActiveTripModal(BuildContext context) {
    final trip = viewModel.activeTrip;
    if (trip == null) return;
    final isDriver = viewModel.currentRole.isDriver;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (pageCtx) => ActiveTripLiveMapPage(
          trip: trip,
          isDriverView: isDriver,
          onCompleteTrip: () {
            final finishedPrice = trip.price;
            viewModel.completeActiveTrip();
            _showTripCompletedRatingDialog(context, finishedPrice);
          },
        ),
      ),
    );
  }

  // DIALOG FULL-SCREEN: PERJALANAN SELESAI & BERI RATING (Persis Layar ke-3 Referensi)
  void _showTripCompletedRatingDialog(BuildContext context, int price) {
    int selectedStars = 5;

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Perjalanan Selesai',
      barrierColor: Colors.black.withValues(alpha: 0.85),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (dialogCtx, _, __) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Scaffold(
              backgroundColor: AlmovaColors.obsidianBlack,
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Lingkaran Emas dengan Ikon Centang Hitam
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AlmovaColors.goldGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AlmovaColors.champagneGold
                                      .withValues(alpha: 0.32),
                                  blurRadius: 28,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 48,
                              color: AlmovaColors.obsidianBlack,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Teks "Perjalanan Selesai!" berwarna Champagne Gold
                          const Text(
                            'Perjalanan Selesai!',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AlmovaColors.champagneGold,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Nominal Harga Putih Besar (Rp 85.000 / sesuai tarif)
                          Text(
                            AlmovaFormatters.idr(price),
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Card Gelap "Beri Rating" dengan 5 Bintang Emas Interaktif
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 22,
                              horizontal: 18,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0E1621),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Beri Rating',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(5, (index) {
                                    final starNumber = index + 1;
                                    final isFilled =
                                        starNumber <= selectedStars;
                                    return GestureDetector(
                                      onTap: () {
                                        setModalState(() {
                                          selectedStars = starNumber;
                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                        ),
                                        child: Icon(
                                          Icons.star_rounded,
                                          size: 38,
                                          color: isFilled
                                              ? AlmovaColors.champagneGold
                                              : Colors.white24,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Tombol Emas "Selesai"
                          AlmovaGoldButton(
                            label: 'Selesai',
                            onPressed: () {
                              Navigator.of(dialogCtx).pop();
                              _showToast(
                                context,
                                'Terima kasih atas rating $selectedStars bintang Anda!',
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // MODAL: NOTIFIKASI (Jika belum izinkan notifikasi, tampilkan dialog Izinkan Notifikasi dulu)
  void _showNotificationsModal(BuildContext context) {
    if (!viewModel.notificationPermissionGranted) {
      showDialog<void>(
        context: context,
        builder: (dialogCtx) {
          return Dialog(
            backgroundColor: AlmovaColors.midnightNavy,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(
                color: AlmovaColors.champagneGold.withValues(alpha: 0.45),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AlmovaColors.champagneGold.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(color: AlmovaColors.champagneGold),
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      size: 30,
                      color: AlmovaColors.champagneGold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Izinkan Notifikasi ALMOVA?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Aktifkan notifikasi agar Anda mendapatkan pemberitahuan langsung saat driver tiba di titik penjemputan, update estimasi waktu tiba, serta info promo eksklusif.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: Color(0xFFCBD5E1),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AlmovaGoldButton(
                    label: 'Izinkan Notifikasi',
                    icon: Icons.notifications_active_rounded,
                    onPressed: () async {
                      Navigator.of(dialogCtx).pop();
                      final granted = await viewModel
                          .requestRealDeviceNotificationPermission();
                      if (!context.mounted) return;
                      _showToast(
                        context,
                        granted
                            ? 'Notifikasi sistem Android aktif! Menampilkan pusat informasi ALMOVA.'
                            : 'Izin notifikasi sistem belum diaktifkan.',
                      );
                      _openNotificationsSheetContent(context);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      viewModel.setNotificationPermission(false);
                      Navigator.of(dialogCtx).pop();
                    },
                    child: const Text(
                      'Jangan Izinkan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AlmovaColors.slateLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
      return;
    }

    _openNotificationsSheetContent(context);
  }

  void _openNotificationsSheetContent(BuildContext context) {
    final isDriver = viewModel.currentRole.isDriver;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDriver ? AlmovaColors.navySurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pusat Informasi ALMOVA',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      viewModel.markNotificationsRead();
                      Navigator.pop(ctx);
                      _showToast(context, 'Semua notifikasi ditandai dibaca.');
                    },
                    child: const Text(
                      'Tandai Dibaca',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AlmovaColors.champagneGold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...viewModel.notifications.map((n) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AlmovaColors.champagneGold.withValues(
                      alpha: 0.18,
                    ),
                    child: Icon(
                      n.icon,
                      size: 18,
                      color: AlmovaColors.champagneGold,
                    ),
                  ),
                  title: Text(
                    n.title,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    n.description,
                    style: const TextStyle(fontSize: 11),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    viewModel.selectTab(n.targetTabIndex);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
