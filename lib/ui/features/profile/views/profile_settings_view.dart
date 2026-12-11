import 'package:flutter/material.dart';
import '../../../../domain/models/almova_models.dart';
import '../../../core/theme/almova_theme.dart';
import '../../../core/widgets/jakarta_map_card.dart';
import '../../shell/view_models/almova_view_model.dart';

/// Halaman Profil, Ganti Akun (Customer/Driver), & Pengaturan ALMOVA.
class ProfileSettingsView extends StatelessWidget {
  const ProfileSettingsView({
    super.key,
    required this.viewModel,
    required this.onOpenWalletSheet,
    required this.onShowToast,
  });

  final AlmovaViewModel viewModel;
  final VoidCallback onOpenWalletSheet;
  final ValueChanged<String> onShowToast;

  @override
  Widget build(BuildContext context) {
    final name = viewModel.currentProfileName;
    final initials = name
        .split(' ')
        .where((e) => e.isNotEmpty)
        .take(2)
        .map((e) => e[0].toUpperCase())
        .join();
    final isDriver = viewModel.currentRole.isDriver;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kartu Profil Utama (Full Width & Centered)
          SizedBox(
            width: double.infinity,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AlmovaColors.midnightNavy,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AlmovaColors.champagneGold.withValues(
                            alpha: 0.65,
                          ),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AlmovaColors.midnightNavy.withValues(
                              alpha: 0.15,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        initials,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AlmovaColors.champagneGold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${viewModel.currentEmail} · ${viewModel.currentPhone}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AlmovaColors.slateMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isDriver
                          ? '${viewModel.currentRole.subtitle} · ${viewModel.currentVehiclePlate}'
                          : viewModel.currentRole.subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AlmovaColors.champagneGold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: () => _showEditNameModal(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 10,
                        ),
                        side: const BorderSide(
                          color: AlmovaColors.champagneGold,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'Ubah Nama Profil',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: isDriver
                              ? AlmovaColors.champagneGold
                              : AlmovaColors.goldDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Ganti Akun Instan (Customer <-> Driver)
          const Text(
            'PINDAH AKUN DEMO (CUSTOMER ↔ DRIVER)',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: AlmovaColors.slateMuted,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isDriver
                              ? 'Ingin mencoba Dashboard Customer?'
                              : 'Ingin mencoba Dashboard Mitra Driver?',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Beralih akun secara instan untuk melihat perbedaan UI/UX dashboard.',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AlmovaColors.slateMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      if (viewModel.activeTrip != null) {
                        onShowToast(
                          'Selesaikan perjalanan aktif sebelum ganti akun.',
                        );
                        return;
                      }
                      final targetRole = isDriver
                          ? AlmovaRole.customer
                          : AlmovaRole.driver;
                      viewModel.quickLoginWithDemoAccount(targetRole);
                      onShowToast(
                        'Berhasil masuk ke Dashboard ${targetRole.label}.',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AlmovaColors.champagneGold,
                      foregroundColor: AlmovaColors.obsidianBlack,
                      textStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isDriver ? 'Ke Akun Customer' : 'Ke Akun Driver',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'NAVIGASI CEPAT & PREFERENSI',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: AlmovaColors.slateMuted,
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: AlmovaColors.champagneGold,
                  ),
                  title: Text(
                    isDriver
                        ? 'Dompet Mitra & Penarikan Dana'
                        : 'ALMOVA Pay & Mutasi Transaksi',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                  onTap: onOpenWalletSheet,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.history_rounded,
                    color: AlmovaColors.champagneGold,
                  ),
                  title: const Text(
                    'Riwayat & Evaluasi Perjalanan',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                  onTap: () => viewModel.selectTab(2),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.my_location_rounded,
                    color: AlmovaColors.champagneGold,
                  ),
                  title: const Text(
                    'Izinkan Lokasi Saya (GPS Presisi)',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    viewModel.locationPermissionGranted
                        ? 'Aktif · ${viewModel.detectedCurrentAddress}'
                        : 'Nonaktif · Ketuk untuk mengizinkan deteksi titik jemput',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10.5),
                  ),
                  activeThumbColor: AlmovaColors.champagneGold,
                  value: viewModel.locationPermissionGranted,
                  onChanged: (granted) async {
                    if (granted) {
                      final ok = await viewModel
                          .requestRealDeviceLocationPermission();
                      if (!context.mounted) return;
                      onShowToast(
                        ok
                            ? 'Akses Lokasi GPS HP aktif: ${viewModel.pickup}'
                            : 'Izin lokasi GPS ditolak.',
                      );
                    } else {
                      viewModel.setLocationPermission(false);
                      onShowToast('Akses Lokasi Saya (GPS) dinonaktifkan.');
                    }
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.notifications_active_rounded,
                    color: AlmovaColors.champagneGold,
                  ),
                  title: const Text(
                    'Izinkan Notifikasi & Status Perjalanan',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    viewModel.notificationPermissionGranted ||
                            viewModel.tripAlertsEnabled
                        ? 'Aktif · Menerima info posisi driver & promo'
                        : 'Nonaktif · Ketuk untuk mengizinkan notifikasi',
                    style: const TextStyle(fontSize: 10.5),
                  ),
                  activeThumbColor: AlmovaColors.champagneGold,
                  value: viewModel.tripAlertsEnabled,
                  onChanged: (granted) async {
                    if (granted) {
                      final ok = await viewModel
                          .requestRealDeviceNotificationPermission();
                      if (!context.mounted) return;
                      onShowToast(
                        ok
                            ? 'Notifikasi sistem Android ALMOVA aktif!'
                            : 'Izin notifikasi sistem belum diaktifkan.',
                      );
                    } else {
                      viewModel.setNotificationPermission(false);
                      onShowToast('Notifikasi ALMOVA dinonaktifkan.');
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.support_agent_rounded,
                color: AlmovaColors.champagneGold,
              ),
              title: const Text(
                'Pusat Bantuan & Layanan Pelanggan 24/7',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
              subtitle: const Text(
                'Penanganan keluhan cepat & terukur di Jakarta',
                style: TextStyle(fontSize: 10.5),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, size: 18),
              onTap: () => _showSupportGuideSheet(context),
            ),
          ),

          const SizedBox(height: 14),

          // Tombol Keluar (Logout) ke Layar Split Screen Awal
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                final err = viewModel.logout();
                if (err != null) {
                  onShowToast(err);
                }
              },
              icon: const Icon(
                Icons.logout_rounded,
                size: 18,
                color: AlmovaColors.roseDanger,
              ),
              label: const Text(
                'Keluar Akun (Kembali ke Halaman Login)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AlmovaColors.roseDanger,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: AlmovaColors.roseDanger.withValues(alpha: 0.45),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),
          const Center(
            child: Text(
              'ALMOVA — Ride Beyond.\nPT Alfatih Meridian Group · Jakarta, Indonesia',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                height: 1.5,
                color: AlmovaColors.slateMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditNameModal(BuildContext context) {
    final controller = TextEditingController(
      text: viewModel.currentProfileName,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AlmovaColors.navySurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            18,
            22,
            24 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ubah Nama Profil',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                ),
              ),
              const SizedBox(height: 16),
              AlmovaGoldButton(
                label: 'Simpan Perubahan',
                onPressed: () {
                  if (controller.text.trim().length < 2) {
                    onShowToast('Nama minimal 2 karakter.');
                    return;
                  }
                  viewModel.updateProfileName(controller.text);
                  Navigator.pop(ctx);
                  onShowToast('Profil berhasil diperbarui.');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSupportGuideSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? AlmovaColors.navySurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Panduan Penggunaan Aplikasi ALMOVA',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              const Text(
                '• Layar Awal Split Screen: Memudahkan Anda masuk atau mendaftar sebagai Pelanggan (Customer) maupun Mitra Pengemudi (Driver).\n'
                '• Dashboard Berbeda: Akun Customer memiliki dashboard pemesanan perjalanan & pilihan armada, sedangkan akun Driver memiliki radar penerimaan order & laporan pendapatan.\n'
                '• Rincian Biaya Transparan: Seluruh komponen biaya ditampilkan sebelum konfirmasi pesanan.',
                style: TextStyle(fontSize: 11.5, height: 1.5),
              ),
              const SizedBox(height: 18),
              AlmovaGoldButton(
                label: 'Mengerti',
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      },
    );
  }
}
