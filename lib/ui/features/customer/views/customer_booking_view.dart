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

/// Halaman Pemesanan Perjalanan Pelanggan (Customer Booking Flow).
class CustomerBookingView extends StatefulWidget {
  const CustomerBookingView({
    super.key,
    required this.viewModel,
    required this.onOpenPromoSheet,
    required this.onOpenActiveTripSheet,
    required this.onShowToast,
  });

  final AlmovaViewModel viewModel;
  final VoidCallback onOpenPromoSheet;
  final VoidCallback onOpenActiveTripSheet;
  final ValueChanged<String> onShowToast;

  @override
  State<CustomerBookingView> createState() => _CustomerBookingViewState();
}

class _CustomerBookingViewState extends State<CustomerBookingView> {
  late final TextEditingController _pickupController;
  late final TextEditingController _destController;

  @override
  void initState() {
    super.initState();
    _pickupController = TextEditingController(text: widget.viewModel.pickup);
    _destController = TextEditingController(text: widget.viewModel.destination);
  }

  @override
  void didUpdateWidget(covariant CustomerBookingView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_pickupController.text != widget.viewModel.pickup) {
      _pickupController.text = widget.viewModel.pickup;
    }
    if (_destController.text != widget.viewModel.destination) {
      _destController.text = widget.viewModel.destination;
    }
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final selectedSvc = vm.selectedService;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Peta Interaktif Real Rute Penjemputan -> Tujuan (Tanpa tertutup card)
          _BookingRouteMapPreview(
            pickup: vm.pickup,
            destination: vm.destination,
            statusLabel: '${selectedSvc.name} · Estimasi ${selectedSvc.eta}',
          ),
          const SizedBox(height: 16),

          // Form Rute Penjemputan & Tujuan
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'RUTE PERJALANAN JAKARTA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: AlmovaColors.slateMuted,
                        ),
                      ),
                      Row(
                        children: [
                          InkWell(
                            onTap: () => _showPopularLocationsSheet(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Rute Populer',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AlmovaColors.midnightNavy,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: () {
                              vm.swapLocations();
                              widget.onShowToast(
                                'Titik penjemputan dan tujuan ditukar.',
                              );
                            },
                            icon: const Icon(Icons.swap_vert_rounded, size: 19),
                            tooltip: 'Tukar Lokasi',
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Lokasi Penjemputan',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AlmovaColors.slateMuted,
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          final granted = await vm
                              .requestRealDeviceLocationPermission();
                          if (!context.mounted) return;
                          widget.onShowToast(
                            granted
                                ? 'Lokasi GPS HP Aktif: ${vm.pickup}'
                                : 'Izin lokasi GPS belum diberikan.',
                          );
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                vm.locationPermissionGranted
                                    ? Icons.check_circle_rounded
                                    : Icons.gps_fixed_rounded,
                                size: 13,
                                color: vm.locationPermissionGranted
                                    ? AlmovaColors.emeraldSuccess
                                    : AlmovaColors.skyInfo,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                vm.locationPermissionGranted
                                    ? 'GPS Aktif'
                                    : 'Gunakan Lokasi Saya',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: vm.locationPermissionGranted
                                      ? AlmovaColors.emeraldSuccess
                                      : AlmovaColors.skyInfo,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _pickupController,
                    onChanged: vm.updatePickup,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(
                        Icons.my_location_rounded,
                        size: 18,
                        color: AlmovaColors.skyInfo,
                      ),
                      hintText: 'Masukkan titik jemput di Jakarta...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tujuan Perjalanan',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AlmovaColors.slateMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _destController,
                    onChanged: vm.updateDestination,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(
                        Icons.place_rounded,
                        size: 18,
                        color: AlmovaColors.goldDark,
                      ),
                      hintText: 'Masukkan lokasi tujuan...',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Pilihan Kategori Layanan (Regular, Premium, Electric)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pilih Kategori Layanan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${selectedSvc.seats} · Terverifikasi',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AlmovaColors.slateMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ...vm.services.map((svc) {
            final isSelected = svc.id == vm.selectedServiceId;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => vm.selectService(svc.id),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFFFDF8)
                        : AlmovaColors.pureWhite,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? AlmovaColors.champagneGold
                          : AlmovaColors.lightBorder,
                      width: isSelected ? 1.8 : 1.0,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AlmovaColors.champagneGold.withValues(
                                alpha: 0.14,
                              ),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: svc.isPremium
                              ? AlmovaColors.midnightNavy
                              : svc.isElectric
                                  ? const Color(0xFF064E3B)
                                  : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          svc.icon,
                          color: svc.isPremium
                              ? AlmovaColors.champagneGold
                              : svc.isElectric
                                  ? const Color(0xFF34D399)
                                  : AlmovaColors.midnightNavy,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    svc.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AlmovaColors.champagneGold.withValues(
                                      alpha: 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    svc.badge,
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      color: AlmovaColors.goldDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              svc.vehicleModel,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AlmovaColors.slateMuted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              svc.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AlmovaColors.slateMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            AlmovaFormatters.idr(svc.price),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            svc.eta,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AlmovaColors.emeraldSuccess,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            size: 18,
                            color: isSelected
                                ? AlmovaColors.champagneGold
                                : AlmovaColors.slateLight,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 6),

          // Metode Pembayaran (ALMOVA Pay, QRIS Instan, Tunai / Cash) & Voucher Promo
          Card(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'METODE PEMBAYARAN',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: AlmovaColors.slateMuted,
                        ),
                      ),
                      Text(
                        'Saldo: ${AlmovaFormatters.idr(vm.customerBalance)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AlmovaColors.midnightNavy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // 3 Pilihan Metode Pembayaran: ALMOVA Pay, QRIS, Tunai (Cash)
                  Row(
                    children: AlmovaPaymentMethod.values.map((method) {
                      final isSelected = vm.selectedPaymentMethod == method;
                      final isLast = method == AlmovaPaymentMethod.values.last;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: isLast ? 0 : 8),
                          child: InkWell(
                            onTap: () => vm.selectPaymentMethod(method),
                            borderRadius: BorderRadius.circular(14),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AlmovaColors.midnightNavy
                                    : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AlmovaColors.champagneGold
                                      : AlmovaColors.lightBorder,
                                  width: isSelected ? 1.5 : 1.0,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    method.icon,
                                    size: 19,
                                    color: isSelected
                                        ? AlmovaColors.champagneGold
                                        : AlmovaColors.midnightNavy,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    method.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected
                                          ? Colors.white
                                          : AlmovaColors.midnightNavy,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          vm.toggleRiderAccountType();
                          widget.onShowToast(
                            'Mode akun diubah ke ${vm.riderAccountType.label}',
                          );
                        },
                        child: Row(
                          children: [
                            const Icon(
                              Icons.business_rounded,
                              size: 16,
                              color: AlmovaColors.goldDark,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Mode: ${vm.riderAccountType.label}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: widget.onOpenPromoSheet,
                        child: Text(
                          vm.activePromoCode.isNotEmpty
                              ? '✓ Promo ${vm.activePromoCode} (-20%)'
                              : '+ Gunakan Promo',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AlmovaColors.goldDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Ringkasan Biaya Transparan & Tombol Konfirmasi
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AlmovaColors.midnightNavy,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AlmovaColors.champagneGold.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ESTIMASI BIAYA TRANSPARAN',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: AlmovaColors.slateLight,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          AlmovaFormatters.idr(vm.totalEstimatedPrice),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AlmovaColors.champagneGold,
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: () => _showFareBreakdownSheet(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Rincian Tarif',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                AlmovaGoldButton(
                  label: 'Pesan ${selectedSvc.name}',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => _showConfirmOrderDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPopularLocationsSheet(BuildContext context) {
    final vm = widget.viewModel;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Titik Lokasi Populer Jakarta',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Ketuk lokasi untuk menetapkan tujuan perjalanan:',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AlmovaColors.slateMuted,
                ),
              ),
              const SizedBox(height: 12),
              ...vm.popularLocations.map((loc) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.place_rounded,
                    color: AlmovaColors.goldDark,
                  ),
                  title: Text(
                    loc,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                  onTap: () {
                    vm.updateDestination(loc);
                    Navigator.pop(ctx);
                    widget.onShowToast('Tujuan diperbarui ke $loc');
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showFareBreakdownSheet(BuildContext context) {
    final vm = widget.viewModel;
    final svc = vm.selectedService;
    final baseFare = (svc.price * 0.35).round();
    final distanceFare = svc.price - baseFare;
    final discount = vm.discountAmount;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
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
                'Transparansi Estimasi Biaya (Bab 8 Blueprint)',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Seluruh komponen tarif ditampilkan di awal tanpa biaya tersembunyi:',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AlmovaColors.slateMuted,
                ),
              ),
              const SizedBox(height: 14),
              _fareRow('Tarif Dasar (${svc.shortName})', AlmovaFormatters.idr(baseFare)),
              _fareRow('Tarif Jarak & Waktu (6,4 km)', AlmovaFormatters.idr(distanceFare)),
              _fareRow('Asuransi & Standar Layanan', 'Termasuk'),
              if (discount > 0)
                _fareRow(
                  'Voucher Retensi (${vm.activePromoCode})',
                  '- ${AlmovaFormatters.idr(discount)}',
                  isHighlight: true,
                ),
              const Divider(height: 22),
              _fareRow(
                'Total Estimasi Pembayaran',
                AlmovaFormatters.idr(vm.totalEstimatedPrice),
                isBold: true,
              ),
              const SizedBox(height: 16),
              AlmovaGoldButton(
                label: 'Mengerti & Lanjutkan',
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _fareRow(
    String label,
    String value, {
    bool isHighlight = false,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 13 : 12,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
              color: isHighlight
                  ? AlmovaColors.emeraldSuccess
                  : AlmovaColors.midnightNavy,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 14 : 12,
              fontWeight: FontWeight.w800,
              color: isHighlight
                  ? AlmovaColors.emeraldSuccess
                  : isBold
                      ? AlmovaColors.goldDark
                      : AlmovaColors.midnightNavy,
            ),
          ),
        ],
      ),
    );
  }

  void _showConfirmOrderDialog(BuildContext context) {
    final vm = widget.viewModel;

    if (vm.activeTrip != null) {
      widget.onShowToast('Masih ada perjalanan aktif yang sedang berlangsung.');
      widget.onOpenActiveTripSheet();
      return;
    }
    if (vm.pickup.trim().isEmpty || vm.destination.trim().isEmpty) {
      widget.onShowToast(
        'Mohon lengkapi lokasi penjemputan dan tujuan perjalanan.',
      );
      return;
    }
    if (vm.selectedPaymentMethod == AlmovaPaymentMethod.almovaPay &&
        vm.customerBalance < vm.totalEstimatedPrice) {
      widget.onShowToast(
        'Saldo ALMOVA Pay belum mencukupi. Silakan Top Up atau pilih QRIS / Tunai.',
      );
      return;
    }

    if (vm.selectedPaymentMethod == AlmovaPaymentMethod.qris) {
      _showQrisPaymentSheet(context);
      return;
    }

    _launchSearchingDriverDialog(context);
  }

  void _showQrisPaymentSheet(BuildContext context) {
    final vm = widget.viewModel;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pembayaran QRIS Instan ALMOVA',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AlmovaColors.midnightNavy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Scan menggunakan aplikasi m-Banking atau e-Wallet Anda',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AlmovaColors.slateMuted,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AlmovaColors.champagneGold,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AlmovaColors.midnightNavy.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'PT ALFATIH MERIDIAN GROUP (ALMOVA)',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AlmovaColors.midnightNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'NMID: ID20260899110024',
                      style: TextStyle(
                        fontSize: 9.5,
                        color: AlmovaColors.slateMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.qr_code_2_rounded,
                        size: 165,
                        color: AlmovaColors.obsidianBlack,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AlmovaFormatters.idr(vm.totalEstimatedPrice),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AlmovaColors.midnightNavy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AlmovaGoldButton(
                label: 'Saya Sudah Bayar QRIS · Cari Driver',
                icon: Icons.verified_rounded,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _launchSearchingDriverDialog(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _launchSearchingDriverDialog(BuildContext context) {
    final vm = widget.viewModel;
    final svc = vm.selectedService;

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Mencari Driver ALMOVA',
      barrierColor: Colors.black.withValues(alpha: 0.88),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (dialogCtx, _, __) {
        return _SearchingAndDriverFoundModal(
          service: svc,
          pickup: vm.pickup,
          destination: vm.destination,
          totalPrice: vm.totalEstimatedPrice,
          onCancel: () {
            Navigator.of(dialogCtx).pop();
            widget.onShowToast('Pencarian armada dibatalkan.');
          },
          onProceedToLiveTracking: () {
            Navigator.of(dialogCtx).pop();
            final error = vm.confirmCustomerBooking();
            if (error != null) {
              widget.onShowToast(error);
            } else {
              widget.onOpenActiveTripSheet();
            }
          },
        );
      },
    );
  }
}

/// Modal Animasi **Mencari Driver Terdekat** -> **Driver Ditemukan** (Nama, Foto Driver,
/// Foto Mobil, Nama Kendaraan, Plat Nomor `B 1829 ALV`, Rating, & Estimasi Jemput).
class _SearchingAndDriverFoundModal extends StatefulWidget {
  const _SearchingAndDriverFoundModal({
    required this.service,
    required this.pickup,
    required this.destination,
    required this.totalPrice,
    required this.onCancel,
    required this.onProceedToLiveTracking,
  });

  final AlmovaServiceCategory service;
  final String pickup;
  final String destination;
  final int totalPrice;
  final VoidCallback onCancel;
  final VoidCallback onProceedToLiveTracking;

  @override
  State<_SearchingAndDriverFoundModal> createState() =>
      _SearchingAndDriverFoundModalState();
}

class _SearchingAndDriverFoundModalState
    extends State<_SearchingAndDriverFoundModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radarController;
  Timer? _searchStepTimer;
  Timer? _foundTimer;

  bool _driverFound = false;
  int _searchStepIndex = 0;

  static const List<String> _searchingMessages = [
    'Memindai armada terdekat di sekitar titik jemput...',
    'Menghubungkan dengan Mitra Driver prioritas (★ 4.9+)...',
    'Mengonfirmasi kesiapan armada menuju lokasi Anda...',
  ];

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _searchStepTimer = Timer.periodic(const Duration(milliseconds: 950), (_) {
      if (!mounted || _driverFound) return;
      setState(() {
        _searchStepIndex = (_searchStepIndex + 1) % _searchingMessages.length;
      });
    });

    // Setelah ~2.8 detik animasi radar mencari driver, tampilkan kartu Driver Ditemukan
    _foundTimer = Timer(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      setState(() {
        _driverFound = true;
      });
    });
  }

  @override
  void dispose() {
    _searchStepTimer?.cancel();
    _foundTimer?.cancel();
    _radarController.dispose();
    super.dispose();
  }

  String get _driverName {
    if (widget.service.isPremium) return 'Hendra Wijaya';
    if (widget.service.isElectric) return 'Rizky Pratama';
    return 'Budi Santoso';
  }

  String get _driverInitials {
    return _driverName
        .split(' ')
        .take(2)
        .map((e) => e[0].toUpperCase())
        .join();
  }

  String get _vehiclePlate {
    if (widget.service.isPremium) return 'B 1829 ALV';
    if (widget.service.isElectric) return 'B 2045 EVX';
    return 'B 1492 ALM';
  }

  String get _vehicleColorAndModel {
    if (widget.service.isPremium) {
      return 'Toyota Alphard Executive · Hitam Metalik';
    }
    if (widget.service.isElectric) {
      return 'Hyundai IONIQ 5 Signature · Midnight Black';
    }
    return 'Toyota Raize GR Sport · Obsidian Black';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 380),
              switchInCurve: Curves.easeOutBack,
              child: _driverFound
                  ? _buildDriverFoundCard(context)
                  : _buildSearchingRadarCard(context),
            ),
          ),
        ),
      ),
    );
  }

  /// Tahap 1: Animasi Radar Mencari Driver ALMOVA
  Widget _buildSearchingRadarCard(BuildContext context) {
    return Container(
      key: const ValueKey('searching_driver_card'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        color: AlmovaColors.midnightNavy,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AlmovaColors.champagneGold.withValues(alpha: 0.45),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.65),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Badge Layanan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AlmovaColors.champagneGold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AlmovaColors.champagneGold.withValues(alpha: 0.45),
              ),
            ),
            child: Text(
              'DISPATCH RADAR · ${widget.service.name.toUpperCase()}',
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: AlmovaColors.champagneGold,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Animasi Gelombang Radar Berdenyut (Pulsing Concentric Rings)
          SizedBox(
            width: 170,
            height: 170,
            child: AnimatedBuilder(
              animation: _radarController,
              builder: (context, _) {
                final t1 = _radarController.value;
                final t2 = (_radarController.value + 0.5) % 1.0;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Gelombang Radar 1
                    Container(
                      width: 64 + (106 * t1),
                      height: 64 + (106 * t1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AlmovaColors.champagneGold.withValues(
                            alpha: (1.0 - t1) * 0.65,
                          ),
                          width: 2.2,
                        ),
                        color: AlmovaColors.champagneGold.withValues(
                          alpha: (1.0 - t1) * 0.12,
                        ),
                      ),
                    ),
                    // Gelombang Radar 2
                    Container(
                      width: 64 + (106 * t2),
                      height: 64 + (106 * t2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AlmovaColors.skyInfo.withValues(
                            alpha: (1.0 - t2) * 0.55,
                          ),
                          width: 1.8,
                        ),
                      ),
                    ),
                    // Inti Lingkaran Radar dengan Ikon Mobil / Logo ALMOVA
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AlmovaColors.goldGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AlmovaColors.champagneGold.withValues(
                              alpha: 0.4,
                            ),
                            blurRadius: 22,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.directions_car_filled_rounded,
                        size: 34,
                        color: AlmovaColors.obsidianBlack,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 22),

          const Text(
            'Mencari Driver Terdekat...',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              _searchingMessages[_searchStepIndex],
              key: ValueKey(_searchStepIndex),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Color(0xFFCBD5E1),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Ringkasan Rute Singkat
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AlmovaColors.navySurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: Theme(
              data: AlmovaTheme.darkTheme(),
              child: RouteTimelineView(
                pickup: widget.pickup,
                destination: widget.destination,
              ),
            ),
          ),
          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: widget.onCancel,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                side: const BorderSide(color: Colors.white24),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Batalkan Pencarian',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Tahap 2: Kartu **Driver Ditemukan!** (Lengkap dengan Nama Driver, Foto/Avatar,
  /// Foto Armada Mobil, Tipe Mobil, & Plat Nomor)
  Widget _buildDriverFoundCard(BuildContext context) {
    return Container(
      key: const ValueKey('driver_found_card'),
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AlmovaColors.midnightNavy,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AlmovaColors.champagneGold,
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.72),
            blurRadius: 34,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Visual Foto Mobil Armada & Badge "Driver Ditemukan!"
          SizedBox(
            height: 155,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Foto Armada Mobil Eksekutif (background.png)
                Image.asset(
                  'background.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                ),
                // Gradient Overlay agar teks dan plat nomor kontras
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AlmovaColors.obsidianBlack.withValues(alpha: 0.55),
                        Colors.transparent,
                        AlmovaColors.midnightNavy,
                      ],
                    ),
                  ),
                ),
                // Badge Hijau Emerald "DRIVER DITEMUKAN!" di kiri atas
                Positioned(
                  top: 14,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AlmovaColors.emeraldSuccess,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'DRIVER DITEMUKAN!',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Badge Plat Nomor Kendaraan Resmi di kanan atas
                Positioned(
                  top: 14,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AlmovaColors.obsidianBlack.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AlmovaColors.champagneGold,
                        width: 1.4,
                      ),
                    ),
                    child: Text(
                      _vehiclePlate,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: AlmovaColors.champagneGold,
                      ),
                    ),
                  ),
                ),
                // Label Foto Armada di kiri bawah foto
                Positioned(
                  bottom: 8,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          _vehicleColorAndModel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AlmovaColors.champagneGold.withValues(
                            alpha: 0.22,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'ETA Jemput ${widget.service.eta}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AlmovaColors.champagneGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Column(
              children: [
                // Profil Driver: Foto/Avatar Driver, Nama Lengkap, Rating & Plat Nomor
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AlmovaColors.navySurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AlmovaColors.champagneGold.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Foto / Avatar Driver dengan Badge Centang Terverifikasi
                      Stack(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: AlmovaColors.goldGradient,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _driverInitials,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: AlmovaColors.obsidianBlack,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: AlmovaColors.midnightNavy,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: AlmovaColors.skyInfo,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      // Nama Driver, Rating, & Detail Mobil + Plat
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _driverName,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        size: 12,
                                        color: AlmovaColors.champagneGold,
                                      ),
                                      SizedBox(width: 3),
                                      Text(
                                        '4.98',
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
                            const SizedBox(height: 4),
                            Text(
                              '${widget.service.name} · Plat $_vehiclePlate',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AlmovaColors.champagneGold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _vehicleColorAndModel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AlmovaColors.slateLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Ringkasan Rute & Total Biaya
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Tarif Transparan',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFCBD5E1),
                        ),
                      ),
                      Text(
                        AlmovaFormatters.idr(widget.totalPrice),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AlmovaColors.champagneGold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Tombol Pantau Live Tracking Peta Real-Time
                AlmovaGoldButton(
                  label: 'Pantau Live Lokasi Driver',
                  icon: Icons.map_rounded,
                  onPressed: widget.onProceedToLiveTracking,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Peta Interaktif Real OpenStreetMap (`flutter_map` + OSRM) untuk menampilkan
/// rute dari **Lokasi Penjemputan (`pickup`) ke Tujuan (`destination`)** di halaman Pesan
/// secara jelas tanpa tertutup card overlay.
class _BookingRouteMapPreview extends StatefulWidget {
  const _BookingRouteMapPreview({
    required this.pickup,
    required this.destination,
    required this.statusLabel,
  });

  final String pickup;
  final String destination;
  final String statusLabel;

  @override
  State<_BookingRouteMapPreview> createState() =>
      _BookingRouteMapPreviewState();
}

class _BookingRouteMapPreviewState extends State<_BookingRouteMapPreview> {
  final MapController _mapController = MapController();
  static const Distance _geoDistance = Distance();

  late LatLng _pickupCoord;
  late LatLng _destCoord;
  List<LatLng> _routePoints = [];
  double _distanceKm = 4.2;
  int _etaMinutes = 12;

  @override
  void initState() {
    super.initState();
    _syncCoordinatesAndRoute(moveCamera: false);
  }

  @override
  void didUpdateWidget(covariant _BookingRouteMapPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pickup != widget.pickup ||
        oldWidget.destination != widget.destination) {
      _syncCoordinatesAndRoute(moveCamera: true);
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _syncCoordinatesAndRoute({required bool moveCamera}) {
    _pickupCoord = _resolveJakartaCoord(
      widget.pickup,
      fallback: const LatLng(-6.2228, 106.8088), // Sudirman / SCBD
      isDestination: false,
    );
    _destCoord = _resolveJakartaCoord(
      widget.destination,
      fallback: const LatLng(-6.1931, 106.8220), // Bundaran HI / Thamrin
      isDestination: true,
    );

    if ((_pickupCoord.latitude - _destCoord.latitude).abs() < 0.001 &&
        (_pickupCoord.longitude - _destCoord.longitude).abs() < 0.001) {
      _destCoord = LatLng(
        _pickupCoord.latitude + 0.0185,
        _pickupCoord.longitude + 0.0110,
      );
    }

    _routePoints = _buildFallbackRoadCurve(_pickupCoord, _destCoord);
    _recomputeMetrics();

    if (moveCamera) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fitRouteCamera();
      });
    }

    _fetchOsrmRoute();
  }

  LatLng _resolveJakartaCoord(
    String placeName, {
    required LatLng fallback,
    required bool isDestination,
  }) {
    final lower = placeName.toLowerCase();
    if (lower.contains('plaza indonesia') ||
        lower.contains('thamrin') ||
        lower.contains('bundaran hi') ||
        lower.contains('hyatt')) {
      return const LatLng(-6.1931, 106.8220);
    }
    if (lower.contains('gambir') || lower.contains('monas')) {
      return const LatLng(-6.1767, 106.8306);
    }
    if (lower.contains('halim') || lower.contains('bandara')) {
      return const LatLng(-6.2666, 106.8913);
    }
    if (lower.contains('kuningan') || lower.contains('mega kuningan')) {
      return const LatLng(-6.2297, 106.8266);
    }
    if (lower.contains('kemang')) {
      return const LatLng(-6.2607, 106.8133);
    }
    if (lower.contains('senopati')) {
      return const LatLng(-6.2329, 106.8077);
    }
    if (lower.contains('pacific place') || lower.contains('senayan')) {
      return isDestination
          ? const LatLng(-6.2254, 106.8012)
          : const LatLng(-6.2275, 106.7988);
    }
    if (lower.contains('sudirman') || lower.contains('scbd')) {
      return isDestination
          ? const LatLng(-6.2088, 106.8222)
          : const LatLng(-6.2228, 106.8088);
    }
    return fallback;
  }

  List<LatLng> _buildFallbackRoadCurve(LatLng start, LatLng end) {
    final mid1 = LatLng(
      start.latitude + (end.latitude - start.latitude) * 0.35 + 0.0022,
      start.longitude + (end.longitude - start.longitude) * 0.30 - 0.0018,
    );
    final mid2 = LatLng(
      start.latitude + (end.latitude - start.latitude) * 0.70 - 0.0015,
      start.longitude + (end.longitude - start.longitude) * 0.74 + 0.0020,
    );
    return [start, mid1, mid2, end];
  }

  void _recomputeMetrics() {
    if (_routePoints.length < 2) return;
    double meters = 0;
    for (int i = 0; i < _routePoints.length - 1; i++) {
      meters += _geoDistance.as(
        LengthUnit.Meter,
        _routePoints[i],
        _routePoints[i + 1],
      );
    }
    _distanceKm = (meters / 1000.0).clamp(0.8, 99.0);
    _etaMinutes = (_distanceKm * 2.4).round().clamp(3, 120);
  }

  Future<void> _fetchOsrmRoute() async {
    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${_pickupCoord.longitude},${_pickupCoord.latitude};'
        '${_destCoord.longitude},${_destCoord.latitude}'
        '?overview=full&geometries=geojson',
      );
      final response =
          await http.get(url).timeout(const Duration(milliseconds: 3500));
      if (!mounted || response.statusCode != 200) return;

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final routes = decoded['routes'] as List<dynamic>?;
      if (routes == null || routes.isEmpty) return;

      final geometry = (routes.first as Map<String, dynamic>)['geometry']
          as Map<String, dynamic>;
      final coords = geometry['coordinates'] as List<dynamic>;
      final pts = coords.map((c) {
        final pair = c as List<dynamic>;
        return LatLng(
          (pair[1] as num).toDouble(),
          (pair[0] as num).toDouble(),
        );
      }).toList();

      if (pts.length > 2 && mounted) {
        setState(() {
          _routePoints = pts;
          _recomputeMetrics();
        });
      }
    } catch (_) {
      // Tetap gunakan rute fallback apabila jaringan dibatasi
    }
  }

  void _fitRouteCamera() {
    final centerLat = (_pickupCoord.latitude + _destCoord.latitude) / 2;
    final centerLng = (_pickupCoord.longitude + _destCoord.longitude) / 2;
    try {
      _mapController.move(LatLng(centerLat, centerLng), 13.4);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final centerLat = (_pickupCoord.latitude + _destCoord.latitude) / 2;
    final centerLng = (_pickupCoord.longitude + _destCoord.longitude) / 2;

    return Container(
      height: 235,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF0D171E),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AlmovaColors.champagneGold.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: AlmovaLuxuryMapBackground(),
          ),
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(centerLat, centerLng),
                initialZoom: 13.4,
                minZoom: 11.0,
                maxZoom: 18.0,
                backgroundColor: Colors.transparent,
              ),
              children: [
                const AlmovaFreeDarkTileLayer(),
                if (_routePoints.length >= 2)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _routePoints,
                        strokeWidth: 5.0,
                        color: AlmovaColors.champagneGold,
                        borderStrokeWidth: 2.0,
                        borderColor: AlmovaColors.obsidianBlack,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    // Marker Lokasi Penjemputan
                    Marker(
                      point: _pickupCoord,
                      width: 110,
                      height: 54,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: AlmovaColors.skyInfo,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: const Text(
                              'Jemput',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AlmovaColors.obsidianBlack,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: AlmovaColors.skyInfo,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Marker Tujuan Perjalanan
                    Marker(
                      point: _destCoord,
                      width: 110,
                      height: 54,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: AlmovaColors.champagneGold,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: const Text(
                              'Tujuan',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AlmovaColors.obsidianBlack,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: AlmovaColors.champagneGold,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AlmovaColors.obsidianBlack,
                                width: 2.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.flag_rounded,
                              size: 10,
                              color: AlmovaColors.obsidianBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Badge Status Kiri Atas
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: AlmovaColors.obsidianBlack.withValues(alpha: 0.86),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AlmovaColors.champagneGold.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AlmovaColors.champagneGold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    widget.statusLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Tombol Pusatkan Rute Kanan Atas
          Positioned(
            top: 12,
            right: 12,
            child: InkWell(
              onTap: _fitRouteCamera,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AlmovaColors.obsidianBlack.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white24),
                ),
                child: const Icon(
                  Icons.center_focus_strong_rounded,
                  size: 16,
                  color: AlmovaColors.champagneGold,
                ),
              ),
            ),
          ),
          // Info Jarak & Waktu Rute Kanan Bawah
          Positioned(
            bottom: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AlmovaColors.midnightNavy.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AlmovaColors.champagneGold.withValues(alpha: 0.45),
                ),
              ),
              child: Text(
                '${_distanceKm.toStringAsFixed(1)} km · ~$_etaMinutes mnt',
                style: const TextStyle(
                  color: AlmovaColors.champagneGold,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
