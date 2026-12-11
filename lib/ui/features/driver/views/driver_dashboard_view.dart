import 'package:flutter/material.dart';
import '../../../../domain/models/almova_models.dart';
import '../../../core/theme/almova_theme.dart';
import '../../../core/widgets/jakarta_map_card.dart';
import '../../shell/view_models/almova_view_model.dart';

/// Halaman Ekosistem Driver App ALMOVA (Bab 6 Blueprint).
class DriverDashboardView extends StatelessWidget {
  const DriverDashboardView({
    super.key,
    required this.viewModel,
    required this.onOpenWalletSheet,
    required this.onOpenActiveTripSheet,
    required this.onShowToast,
  });

  final AlmovaViewModel viewModel;
  final VoidCallback onOpenWalletSheet;
  final VoidCallback onOpenActiveTripSheet;
  final ValueChanged<String> onShowToast;

  @override
  Widget build(BuildContext context) {
    final firstName = viewModel.currentProfileName.split(' ').first;
    final activeTrip = viewModel.activeTrip;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Status Mitra Pengemudi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mitra Pengemudi Terverifikasi · Jakarta',
                      style: TextStyle(
                        fontSize: 11,
                        color: AlmovaColors.slateLight,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$firstName · B 1829 ALV',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () {
                  viewModel.toggleDriverOnline();
                  onShowToast(
                    viewModel.isDriverOnline
                        ? 'Status Mitra Online: Siap menerima order.'
                        : 'Status Mitra Offline.',
                  );
                },
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: viewModel.isDriverOnline
                        ? AlmovaColors.emeraldSuccess.withValues(alpha: 0.16)
                        : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: viewModel.isDriverOnline
                          ? AlmovaColors.emeraldSuccess.withValues(alpha: 0.4)
                          : Colors.white24,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: viewModel.isDriverOnline
                              ? AlmovaColors.emeraldSuccess
                              : AlmovaColors.slateMuted,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        viewModel.isDriverOnline
                            ? 'Siap Terima Order'
                            : 'Status Offline',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: viewModel.isDriverOnline
                              ? const Color(0xFF6EE7B7)
                              : AlmovaColors.slateLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          JakartaMapCard(
            height: 235,
            statusLabel: viewModel.isDriverOnline
                ? 'Radar Dispatch Aktif · SCBD & Senayan'
                : 'Radar Dispatch Nonaktif',
          ),

          const SizedBox(height: 14),

          // Kartu Order Masuk / Perjalanan Aktif / Menunggu
          if (activeTrip != null)
            _buildDriverActiveTripCard(activeTrip)
          else if (viewModel.isDriverOnline &&
              viewModel.isIncomingOrderAvailable)
            _buildIncomingPriorityOrderCard()
          else
            _buildIdleRadarCard(),

          const SizedBox(height: 16),

          // Metrik Kualitas Pengemudi (Bab 9 Ukuran Keberhasilan)
          Row(
            children: [
              Expanded(
                child: _DriverKpiCard(
                  label: 'Pendapatan Hari Ini',
                  value: 'Rp 640rb',
                  subtext: '9 Perjalanan',
                  valueColor: AlmovaColors.champagneGold,
                  onTap: onOpenWalletSheet,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: _DriverKpiCard(
                  label: 'Acceptance Rate',
                  value: '94,2%',
                  subtext: 'Target >90%',
                  valueColor: Colors.white,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: _DriverKpiCard(
                  label: 'Pembatalan',
                  value: '1,2%',
                  subtext: 'Standar <5%',
                  valueColor: AlmovaColors.emeraldSuccess,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Dompet Mitra & Insentif Kualitas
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
                        'Dompet Mitra & Target Kualitas Harian',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        AlmovaFormatters.idr(viewModel.driverBalance),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AlmovaColors.champagneGold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: 0.9,
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AlmovaColors.champagneGold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '9 / 10 trip selesai · Rating ★ 4.98',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AlmovaColors.slateLight,
                        ),
                      ),
                      TextButton(
                        onPressed: onOpenWalletSheet,
                        child: const Text(
                          'Tarik Dana →',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AlmovaColors.champagneGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomingPriorityOrderCard() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: AlmovaColors.champagneGold.withValues(alpha: 0.5),
          width: 1.4,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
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
                    color: AlmovaColors.champagneGold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 14,
                        color: AlmovaColors.champagneGold,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Order Prioritas Masuk',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AlmovaColors.champagneGold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'ALMOVA Premium · 6,4 km',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AlmovaColors.slateLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const RouteTimelineView(
              pickup: 'Menara Sudirman, SCBD Jakarta',
              destination: 'Pacific Place Mall, Senayan',
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AlmovaColors.champagneGold.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      'AP',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AlmovaColors.champagneGold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Aditya Pratama',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '★ 4.98 · Pelanggan Eksekutif · ALMOVA Pay',
                          style: TextStyle(
                            fontSize: 10,
                            color: AlmovaColors.slateLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AlmovaColors.emeraldSuccess.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Mitra Fleet',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF6EE7B7),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Estimasi Pendapatan Bersih Mitra',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AlmovaColors.slateLight,
                  ),
                ),
                Text(
                  'Rp 100.000',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AlmovaColors.champagneGold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      viewModel.rejectIncomingOrder();
                      onShowToast('Order dialihkan ke mitra terdekat lainnya.');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AlmovaColors.slateLight,
                      side: const BorderSide(color: Colors.white24),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Lewati'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: AlmovaGoldButton(
                    label: 'Terima Order',
                    icon: Icons.check_rounded,
                    onPressed: () {
                      final err = viewModel.acceptDriverOrder();
                      if (err != null) {
                        onShowToast(err);
                      } else {
                        onOpenActiveTripSheet();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverActiveTripCard(AlmovaTrip trip) {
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
                const Text(
                  'ORDER MITRA AKTIF',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AlmovaColors.emeraldSuccess,
                  ),
                ),
                Text(
                  '${trip.id} · ${trip.serviceName}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AlmovaColors.slateLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            RouteTimelineView(
              pickup: trip.pickup,
              destination: trip.destination,
            ),
            const SizedBox(height: 14),
            AlmovaGoldButton(
              label: 'Buka Peta Monitoring Live & Selesaikan',
              icon: Icons.map_rounded,
              onPressed: onOpenActiveTripSheet,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdleRadarCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(
              Icons.radar_rounded,
              size: 32,
              color: AlmovaColors.champagneGold,
            ),
            const SizedBox(height: 10),
            Text(
              viewModel.isDriverOnline
                  ? 'Menunggu Order Berikutnya'
                  : 'Anda Sedang Offline',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              viewModel.isDriverOnline
                  ? 'Sistem dispatch sedang memindai permintaan di sekitar Jakarta Selatan.'
                  : 'Aktifkan status online untuk mulai menerima pesanan pelanggan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AlmovaColors.slateLight,
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: () {
                if (viewModel.isDriverOnline) {
                  viewModel.refreshIncomingOrder();
                  onShowToast('Simulasi order prioritas baru dimuat.');
                } else {
                  viewModel.toggleDriverOnline();
                  onShowToast('Status Online diaktifkan.');
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AlmovaColors.champagneGold,
                side: const BorderSide(color: AlmovaColors.champagneGold),
              ),
              child: Text(
                viewModel.isDriverOnline
                    ? 'Simulasikan Order Masuk'
                    : 'Aktifkan Status Online',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriverKpiCard extends StatelessWidget {
  const _DriverKpiCard({
    required this.label,
    required this.value,
    required this.subtext,
    required this.valueColor,
    this.onTap,
  });

  final String label;
  final String value;
  final String subtext;
  final Color valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9.5,
                  color: AlmovaColors.slateLight,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: valueColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtext,
                style: const TextStyle(
                  fontSize: 9,
                  color: AlmovaColors.slateLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

