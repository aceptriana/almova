import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../../../../domain/models/almova_models.dart';
import '../../../core/theme/almova_theme.dart';
import '../../../core/widgets/jakarta_map_card.dart';
import '../../shell/view_models/almova_view_model.dart';

/// Halaman Beranda Pelanggan ALMOVA (Customer Dashboard).
class CustomerHomeView extends StatelessWidget {
  const CustomerHomeView({
    super.key,
    required this.viewModel,
    required this.onOpenWalletSheet,
    required this.onOpenPromoSheet,
    required this.onOpenActiveTripSheet,
  });

  final AlmovaViewModel viewModel;
  final VoidCallback onOpenWalletSheet;
  final VoidCallback onOpenPromoSheet;
  final VoidCallback onOpenActiveTripSheet;

  @override
  Widget build(BuildContext context) {
    final firstName = viewModel.currentProfileName.split(' ').first;
    final activeTrip = viewModel.activeTrip;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sambutan Personal & Badge Tagline
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamat datang kembali,',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AlmovaColors.slateMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$firstName, mau pergi ke mana?',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AlmovaColors.midnightNavy,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AlmovaColors.midnightNavy,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AlmovaColors.champagneGold.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 13,
                      color: AlmovaColors.champagneGold,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Customer VIP',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: AlmovaColors.champagneGold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Midnight Navy & Champagne Gold Hero Card
          _buildHeroBanner(context),

          const SizedBox(height: 14),

          // Kartu Perjalanan Aktif atau Pencarian Cepat Tujuan
          if (activeTrip != null)
            _buildActiveTripCard(activeTrip)
          else
            _buildQuickDestinationCard(context),

          const SizedBox(height: 22),

          // Portofolio Layanan ALMOVA
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pilih Layanan ALMOVA',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AlmovaColors.midnightNavy,
                ),
              ),
              TextButton(
                onPressed: () => _showServiceStandardsSheet(context),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(50, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Detail Armada →',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AlmovaColors.goldDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: viewModel.services.map((service) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: service.id == viewModel.services.last.id ? 0 : 10,
                  ),
                  child: _ServicePortfolioTile(
                    service: service,
                    onTap: () => viewModel.selectService(
                      service.id,
                      goToBooking: true,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          // Baris Dompet ALMOVA Pay & Voucher Promo
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.account_balance_wallet_rounded,
                  iconBg: AlmovaColors.midnightNavy,
                  iconColor: AlmovaColors.champagneGold,
                  subtitle: 'ALMOVA Pay',
                  title: AlmovaFormatters.idr(viewModel.customerBalance),
                  trailingIcon: Icons.add_circle_outline_rounded,
                  onTap: onOpenWalletSheet,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.local_offer_rounded,
                  iconBg: const Color(0xFFFEF3C7),
                  iconColor: AlmovaColors.goldDark,
                  subtitle: 'Voucher Promo',
                  title: viewModel.activePromoCode.isNotEmpty
                      ? 'Aktif (-20%)'
                      : 'RIDEBEYOND',
                  trailingIcon: Icons.chevron_right_rounded,
                  onTap: onOpenPromoSheet,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Jaminan Layanan Pelanggan
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AlmovaColors.navyLuxuryGradient,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AlmovaColors.champagneGold.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AlmovaColors.champagneGold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'JAMINAN LAYANAN ALMOVA',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: AlmovaColors.champagneGold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Standar Pelayanan Konsisten & Terukur',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Estimasi biaya transparan di awal, pengemudi terverifikasi, dan perjalanan aman di Jakarta.',
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.4,
                          color: Color(0xFFCBD5E1),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.verified_user_rounded,
                    color: AlmovaColors.champagneGold,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AlmovaColors.obsidianBlack,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AlmovaColors.champagneGold.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: AlmovaColors.midnightNavy.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Gambar Latar Resmi C:\ACEP\almova\home.png
          Positioned.fill(
            child: Image.asset(
              'home.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              filterQuality: FilterQuality.high,
            ),
          ),

          // Gradasi gelap tipis di sisi kiri agar teks putih tetap tajam & mudah dibaca
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: const [0.0, 0.58, 1.0],
                  colors: [
                    AlmovaColors.obsidianBlack.withValues(alpha: 0.88),
                    AlmovaColors.midnightNavy.withValues(alpha: 0.62),
                    AlmovaColors.obsidianBlack.withValues(alpha: 0.18),
                  ],
                ),
              ),
            ),
          ),

          // Konten Teks & Tombol Hero Banner
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AlmovaColors.obsidianBlack.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AlmovaColors.champagneGold.withValues(alpha: 0.55),
                    ),
                  ),
                  child: const Text(
                    'ALMOVA — RIDE BEYOND.',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: AlmovaColors.champagneGold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Perjalanan Premium,\ndi Genggaman Anda.',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Nikmati mobilitas urban & eksekutif dengan armada terstandarisasi di Jakarta.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: Color(0xFFE2E8F0),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: onOpenPromoSheet,
                
                  label: const Text('Lihat Promo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AlmovaColors.champagneGold,
                    foregroundColor: AlmovaColors.obsidianBlack,
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickDestinationCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AlmovaColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: AlmovaColors.midnightNavy.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        children: [
          // Baris 1: Lokasi Anda (Jika belum izin lokasi -> muncul dialog Izinkan Lokasi Saya, lalu buka Peta & Autocomplete)
          InkWell(
            onTap: () {
              if (!viewModel.locationPermissionGranted) {
                _showLocationPermissionDialog(
                  context,
                  onAllowed: () => _showMapAddressAutocompleteModal(
                    context,
                    isPickup: true,
                  ),
                );
              } else {
                _showMapAddressAutocompleteModal(
                  context,
                  isPickup: true,
                );
              }
            },
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F6F9),
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AlmovaColors.midnightNavy,
                          width: 3.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Lokasi Anda',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AlmovaColors.slateMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          viewModel.pickup,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AlmovaColors.midnightNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: AlmovaColors.midnightNavy,
                  ),
                ],
              ),
            ),
          ),

          // Garis Penghubung Vertikal & Divider Halus
          Row(
            children: [
              SizedBox(
                width: 40,
                height: 18,
                child: Center(
                  child: Container(
                    width: 1.5,
                    height: 18,
                    color: const Color(0xFFE2E8F0),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF1F5F9),
                ),
              ),
            ],
          ),

          // Baris 2: Tujuan (Terintegrasi Maps & Rekomendasi Alamat Otomatis)
          InkWell(
            onTap: () => _showMapAddressAutocompleteModal(
              context,
              isPickup: false,
            ),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F6F9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      size: 20,
                      color: AlmovaColors.goldDark,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tujuan',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AlmovaColors.slateMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          viewModel.destination.isEmpty
                              ? 'Pilih tujuan Anda'
                              : viewModel.destination,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: viewModel.destination.isEmpty
                                ? AlmovaColors.slateMuted
                                : AlmovaColors.midnightNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: AlmovaColors.midnightNavy,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMapAddressAutocompleteModal(
    BuildContext context, {
    required bool isPickup,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _MapAddressAutocompleteSheet(
        viewModel: viewModel,
        initialIsPickup: isPickup,
      ),
    );
  }

  void _showLocationPermissionDialog(
    BuildContext context, {
    VoidCallback? onAllowed,
  }) {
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
                    Icons.my_location_rounded,
                    size: 30,
                    color: AlmovaColors.champagneGold,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Izinkan Akses Lokasi Saya?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'ALMOVA memerlukan akses lokasi GPS (Presisi Tinggi) untuk mendeteksi titik penjemputan Anda secara otomatis dan menampilkan pergerakan armada secara real-time.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
                const SizedBox(height: 18),
                AlmovaGoldButton(
                  label: 'Saat Aplikasi Digunakan (Izinkan)',
                  icon: Icons.check_circle_rounded,
                  onPressed: () async {
                    Navigator.of(dialogCtx).pop();
                    final granted =
                        await viewModel.requestRealDeviceLocationPermission();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AlmovaColors.midnightNavy,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(
                            color: AlmovaColors.champagneGold,
                          ),
                        ),
                        content: Text(
                          granted
                              ? 'GPS Aktif! Lokasi Anda: ${viewModel.pickup}'
                              : 'Izin lokasi GPS tidak diberikan.',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                    onAllowed?.call();
                  },
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    viewModel.setLocationPermission(false);
                    Navigator.of(dialogCtx).pop();
                    onAllowed?.call();
                  },
                  child: const Text(
                    'Pilih Manual di Peta',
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
  }

  Widget _buildActiveTripCard(AlmovaTrip trip) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AlmovaColors.champagneGold, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AlmovaColors.emeraldSuccess.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: AlmovaColors.emeraldSuccess,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Pengemudi Menuju Lokasi',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AlmovaColors.emeraldSuccess,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${trip.id} · ${trip.serviceName}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AlmovaColors.slateMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            RouteTimelineView(
              pickup: trip.pickup,
              destination: trip.destination,
            ),
            const SizedBox(height: 14),
            AlmovaGoldButton(
              label: 'Pantau & Detail Perjalanan',
              icon: Icons.map_rounded,
              onPressed: onOpenActiveTripSheet,
            ),
          ],
        ),
      ),
    );
  }

  void _showServiceStandardsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Standar Layanan Armada ALMOVA',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AlmovaColors.midnightNavy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Setiap kategori layanan memiliki standar kenyamanan kendaraan dan protokol pengemudi tersendiri.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AlmovaColors.slateMuted,
                ),
              ),
              const SizedBox(height: 14),
              ...viewModel.services.map((svc) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AlmovaColors.lightBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            svc.name,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            AlmovaFormatters.idr(svc.price),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AlmovaColors.goldDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        svc.description,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AlmovaColors.slateMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        svc.specs,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AlmovaColors.midnightNavy,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _ServicePortfolioTile extends StatelessWidget {
  const _ServicePortfolioTile({
    required this.service,
    required this.onTap,
  });

  final AlmovaServiceCategory service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgIcon = service.isPremium
        ? AlmovaColors.midnightNavy
        : service.isElectric
            ? const Color(0xFF064E3B)
            : const Color(0xFFF1F5F9);
    final fgIcon = service.isPremium
        ? AlmovaColors.champagneGold
        : service.isElectric
            ? const Color(0xFF34D399)
            : AlmovaColors.midnightNavy;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: bgIcon,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(service.icon, color: fgIcon, size: 21),
              ),
              const SizedBox(height: 12),
              Text(
                service.shortName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AlmovaColors.midnightNavy,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                service.badge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: AlmovaColors.slateMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom Sheet Pencarian Alamat Otomatis (Auto-Field Recommendation) + Peta OpenStreetMap Interaktif.
class _MapAddressAutocompleteSheet extends StatefulWidget {
  const _MapAddressAutocompleteSheet({
    required this.viewModel,
    required this.initialIsPickup,
  });

  final AlmovaViewModel viewModel;
  final bool initialIsPickup;

  @override
  State<_MapAddressAutocompleteSheet> createState() =>
      _MapAddressAutocompleteSheetState();
}

class _MapAddressAutocompleteSheetState
    extends State<_MapAddressAutocompleteSheet> {
  final MapController _mapController = MapController();
  late final TextEditingController _searchController;
  late bool _editingPickup;
  late LatLng _selectedCoord;
  Timer? _debounceTimer;
  bool _isSearchingApi = false;

  // Daftar rekomendasi lokasi Jakarta lengkap beserta koordinat GPS aslinya
  static const List<(String, String, LatLng)> _jakartaDirectory = [
    (
      'Jl. Sudirman No. 123, Jakarta',
      'Jenderal Sudirman, Karet Tengsin, Jakarta Pusat',
      LatLng(-6.2088, 106.8222),
    ),
    (
      'Menara Sudirman, SCBD Jakarta',
      'Jl. Jend. Sudirman Kav. 60, Senayan, Jakarta Selatan',
      LatLng(-6.2246, 106.8096),
    ),
    (
      'Pacific Place Mall, Senayan',
      'SCBD Lot 3-5, Jl. Jend. Sudirman, Jakarta Selatan',
      LatLng(-6.2254, 106.8097),
    ),
    (
      'Plaza Indonesia, Thamrin',
      'Jl. M.H. Thamrin Kav. 28-30, Gondangdia, Jakarta Pusat',
      LatLng(-6.1931, 106.8220),
    ),
    (
      'Grand Indonesia, Bundaran HI',
      'Jl. M.H. Thamrin No. 1, Menteng, Jakarta Pusat',
      LatLng(-6.1950, 106.8198),
    ),
    (
      'Stasiun Gambir, Jakarta Pusat',
      'Jl. Medan Merdeka Timur No. 1, Gambir, Jakarta Pusat',
      LatLng(-6.1767, 106.8306),
    ),
    (
      'Mega Kuningan Business District',
      'Kawasan Mega Kuningan, Setiabudi, Jakarta Selatan',
      LatLng(-6.2297, 106.8266),
    ),
    (
      'Senayan City Mall, Jakarta Pusat',
      'Jl. Asia Afrika Lot 19, Gelora, Tanah Abang',
      LatLng(-6.2275, 106.7988),
    ),
    (
      'Kemang Village Residence, Jakarta Selatan',
      'Jl. Pangeran Antasari No. 36, Bangka, Mampang Prapatan',
      LatLng(-6.2607, 106.8133),
    ),
    (
      'Bandara Halim Perdanakusuma',
      'Jl. Halim Perdanakusuma, Makasar, Jakarta Timur',
      LatLng(-6.2666, 106.8913),
    ),
    (
      'Pondok Indah Mall (PIM 2), Jakarta Selatan',
      'Jl. Metro Pondok Indah, Kebayoran Lama, Jakarta Selatan',
      LatLng(-6.2655, 106.7844),
    ),
  ];

  List<(String, String, LatLng)> _suggestions = _jakartaDirectory;

  @override
  void initState() {
    super.initState();
    _editingPickup = widget.initialIsPickup;
    final currentText =
        _editingPickup ? widget.viewModel.pickup : widget.viewModel.destination;
    _searchController = TextEditingController(text: currentText);
    _selectedCoord = _coordFromAddress(currentText);
    _filterLocalSuggestions(currentText);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  LatLng _coordFromAddress(String address) {
    final lower = address.toLowerCase();
    for (final item in _jakartaDirectory) {
      if (item.$1.toLowerCase().contains(lower) ||
          lower.contains(item.$1.split(',').first.toLowerCase())) {
        return item.$3;
      }
    }
    return const LatLng(-6.2088, 106.8222);
  }

  void _filterLocalSuggestions(String query) {
    final q = query.trim().toLowerCase();
    final localMatches = q.isEmpty
        ? _jakartaDirectory
        : _jakartaDirectory.where((item) {
            return item.$1.toLowerCase().contains(q) ||
                item.$2.toLowerCase().contains(q);
          }).toList();

    setState(() {
      _suggestions =
          localMatches.isEmpty ? _jakartaDirectory.take(5).toList() : localMatches;
    });

    // Query juga Nominatim OpenStreetMap API untuk rekomendasi alamat real-time
    _debounceTimer?.cancel();
    if (q.length >= 3) {
      _debounceTimer = Timer(const Duration(milliseconds: 380), () {
        _queryNominatimOpenStreetMap(q);
      });
    }
  }

  Future<void> _queryNominatimOpenStreetMap(String query) async {
    if (!mounted) return;
    setState(() => _isSearchingApi = true);
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search'
        '?q=${Uri.encodeQueryComponent('$query Jakarta')}'
        '&format=json&addressdetails=1&limit=5&countrycodes=id',
      );
      final resp = await http.get(
        uri,
        headers: {'User-Agent': 'id.almova.mobile/1.0'},
      ).timeout(const Duration(milliseconds: 3000));

      if (!mounted) return;
      if (resp.statusCode == 200) {
        final list = jsonDecode(resp.body) as List<dynamic>;
        if (list.isNotEmpty) {
          final apiResults = list.map((raw) {
            final map = raw as Map<String, dynamic>;
            final displayName = (map['display_name'] as String? ?? '').trim();
            final parts = displayName.split(',');
            final title = parts.take(2).join(',').trim();
            final subtitle = parts.skip(2).take(3).join(',').trim();
            final lat = double.tryParse('${map['lat']}') ?? -6.2088;
            final lon = double.tryParse('${map['lon']}') ?? 106.8222;
            return (
              title.isEmpty ? displayName : title,
              subtitle.isEmpty ? 'Jakarta, Indonesia' : subtitle,
              LatLng(lat, lon),
            );
          }).toList();

          setState(() {
            _suggestions = [
              ...apiResults,
              ..._jakartaDirectory.take(4),
            ];
          });
        }
      }
    } catch (_) {
      // Tetap gunakan rekomendasi direktori lokal apabila jaringan dibatasi
    } finally {
      if (mounted) {
        setState(() => _isSearchingApi = false);
      }
    }
  }

  /// Reverse Geocoding saat pengguna menggeser/mengetuk titik di peta
  Future<void> _reverseGeocodeMapTap(LatLng point) async {
    setState(() {
      _selectedCoord = point;
    });

    // Cari alamat terdekat dari direktori Jakarta sebagai nilai instan
    const dist = Distance();
    var nearest = _jakartaDirectory.first;
    var minMeters = double.infinity;
    for (final entry in _jakartaDirectory) {
      final d = dist.as(LengthUnit.Meter, point, entry.$3);
      if (d < minMeters) {
        minMeters = d;
        nearest = entry;
      }
    }

    final instantAddress = minMeters < 450
        ? nearest.$1
        : 'Dekat ${nearest.$1.split(',').first}, Jakarta';

    setState(() {
      _searchController.text = instantAddress;
    });

    if (_editingPickup) {
      widget.viewModel.updatePickup(instantAddress);
    } else {
      widget.viewModel.updateDestination(instantAddress);
    }
  }

  void _selectAddressSuggestion((String, String, LatLng) item) {
    setState(() {
      _searchController.text = item.$1;
      _selectedCoord = item.$3;
    });

    try {
      _mapController.move(item.$3, 15.8);
    } catch (_) {}

    if (_editingPickup) {
      widget.viewModel.updatePickup(item.$1);
    } else {
      widget.viewModel.updateDestination(item.$1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.86,
        child: Column(
          children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _editingPickup
                      ? 'Pilih Titik Lokasi Anda'
                      : 'Pilih Tujuan Perjalanan',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AlmovaColors.midnightNavy,
                  ),
                ),
                // Switcher Cepat antara Lokasi Anda vs Tujuan
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MiniTargetChip(
                        label: 'Lokasi Anda',
                        active: _editingPickup,
                        onTap: () {
                          setState(() {
                            _editingPickup = true;
                            _searchController.text = widget.viewModel.pickup;
                            _selectedCoord =
                                _coordFromAddress(widget.viewModel.pickup);
                            _filterLocalSuggestions('');
                          });
                          try {
                            _mapController.move(_selectedCoord, 15.5);
                          } catch (_) {}
                        },
                      ),
                      _MiniTargetChip(
                        label: 'Tujuan',
                        active: !_editingPickup,
                        onTap: () {
                          setState(() {
                            _editingPickup = false;
                            _searchController.text =
                                widget.viewModel.destination;
                            _selectedCoord =
                                _coordFromAddress(widget.viewModel.destination);
                            _filterLocalSuggestions('');
                          });
                          try {
                            _mapController.move(_selectedCoord, 15.5);
                          } catch (_) {}
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Preview Peta OpenStreetMap Interaktif (Bisa diketuk langsung untuk auto-fill alamat)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 185,
                width: double.infinity,
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: AlmovaLuxuryMapBackground(),
                    ),
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _selectedCoord,
                        initialZoom: 15.4,
                        backgroundColor: Colors.transparent,
                        onTap: (_, latLng) => _reverseGeocodeMapTap(latLng),
                      ),
                      children: [
                        const AlmovaFreeDarkTileLayer(),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _selectedCoord,
                              width: 48,
                              height: 48,
                              child: Icon(
                                Icons.location_pin,
                                size: 42,
                                color: _editingPickup
                                    ? AlmovaColors.skyInfo
                                    : AlmovaColors.champagneGold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AlmovaColors.midnightNavy.withValues(
                            alpha: 0.88,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Ketuk peta atau pilih rekomendasi alamat di bawah',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Input Pencarian Auto-Complete Alamat
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              onChanged: _filterLocalSuggestions,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AlmovaColors.midnightNavy,
              ),
              decoration: InputDecoration(
                hintText: _editingPickup
                    ? 'Ketik nama jalan / gedung penjemputan...'
                    : 'Ketik tujuan perjalanan Anda di Jakarta...',
                prefixIcon: Icon(
                  _editingPickup
                      ? Icons.radio_button_checked_rounded
                      : Icons.location_on_rounded,
                  size: 19,
                  color: _editingPickup
                      ? AlmovaColors.midnightNavy
                      : AlmovaColors.goldDark,
                ),
                suffixIcon: _isSearchingApi
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _filterLocalSuggestions('');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Daftar Rekomendasi Alamat Otomatis
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, index) {
                final item = _suggestions[index];
                final isCurrent = item.$1 == _searchController.text;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: isCurrent
                        ? AlmovaColors.champagneGold.withValues(alpha: 0.25)
                        : const Color(0xFFF1F5F9),
                    child: Icon(
                      Icons.place_rounded,
                      size: 18,
                      color: isCurrent
                          ? AlmovaColors.goldDark
                          : AlmovaColors.midnightNavy,
                    ),
                  ),
                  title: Text(
                    item.$1,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AlmovaColors.midnightNavy,
                    ),
                  ),
                  subtitle: Text(
                    item.$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AlmovaColors.slateMuted,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.north_west_rounded,
                    size: 16,
                    color: AlmovaColors.slateMuted,
                  ),
                  onTap: () => _selectAddressSuggestion(item),
                );
              },
            ),
          ),

          // Tombol Konfirmasi Lokasi & Lanjut ke Pemesanan
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              18 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: AlmovaGoldButton(
              label: 'Gunakan Alamat Ini & Lanjutkan',
              icon: Icons.check_circle_rounded,
              onPressed: () {
                final text = _searchController.text.trim();
                if (text.isNotEmpty) {
                  if (_editingPickup) {
                    widget.viewModel.updatePickup(text);
                  } else {
                    widget.viewModel.updateDestination(text);
                  }
                }
                Navigator.of(context).pop();
                if (!_editingPickup) {
                  widget.viewModel.selectTab(1);
                }
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _MiniTargetChip extends StatelessWidget {
  const _MiniTargetChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AlmovaColors.midnightNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: active ? AlmovaColors.champagneGold : AlmovaColors.slateMuted,
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.subtitle,
    required this.title,
    required this.trailingIcon,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String subtitle;
  final String title;
  final IconData trailingIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: AlmovaColors.slateMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AlmovaColors.midnightNavy,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(trailingIcon, size: 18, color: AlmovaColors.goldDark),
            ],
          ),
        ),
      ),
    );
  }
}
