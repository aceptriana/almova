import 'package:flutter/material.dart';
import '../../../../domain/models/almova_models.dart';
import '../../../core/theme/almova_theme.dart';
import '../../../core/widgets/jakarta_map_card.dart';
import '../../shell/view_models/almova_view_model.dart';

/// Halaman Riwayat & Evaluasi Perjalanan ALMOVA.
class TripHistoryView extends StatelessWidget {
  const TripHistoryView({
    super.key,
    required this.viewModel,
  });

  final AlmovaViewModel viewModel;

  static const List<String> _filters = ['Semua', 'Selesai', 'Dibatalkan'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final list = viewModel.filteredTripHistory;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rekam jejak perjalanan transparan & terukur.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AlmovaColors.slateMuted,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AlmovaColors.champagneGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Terverifikasi',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: AlmovaColors.champagneGold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Filter Chips
          Row(
            children: _filters.map((f) {
              final selected = viewModel.historyFilter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => viewModel.setHistoryFilter(f),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: selected ? AlmovaColors.goldGradient : null,
                      color: selected
                          ? null
                          : isDark
                              ? AlmovaColors.navySurface
                              : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? AlmovaColors.champagneGold
                            : isDark
                                ? Colors.white12
                                : AlmovaColors.lightBorder,
                      ),
                    ),
                    child: Text(
                      f,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? AlmovaColors.obsidianBlack
                            : AlmovaColors.slateMuted,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          if (list.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Text('Belum ada riwayat perjalanan pada kategori ini.'),
                ),
              ),
            )
          else
            ...list.map((trip) => _buildTripItemCard(context, trip)),
        ],
      ),
    );
  }

  Widget _buildTripItemCard(BuildContext context, AlmovaTrip trip) {
    final isCompleted = trip.status == 'Selesai';
    final displayPrice = viewModel.currentRole.isDriver
        ? (trip.price * 0.80).round()
        : trip.price;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          onTap: () => _showTripDetailSheet(context, trip),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${trip.dateLabel} · ${trip.id}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AlmovaColors.slateMuted,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? AlmovaColors.emeraldSuccess.withValues(alpha: 0.14)
                            : AlmovaColors.roseDanger.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        trip.status,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isCompleted
                              ? AlmovaColors.emeraldSuccess
                              : AlmovaColors.roseDanger,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                RouteTimelineView(
                  pickup: trip.pickup,
                  destination: trip.destination,
                ),
                const Divider(height: 24),
                // Baris Informasi Driver, Plat Nomor, & Metode Pembayaran pada Kartu Riwayat
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AlmovaColors.midnightNavy,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color:
                              AlmovaColors.champagneGold.withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 17,
                        color: AlmovaColors.champagneGold,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  trip.driverName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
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
                                  color: AlmovaColors.midnightNavy,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: AlmovaColors.champagneGold
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Text(
                                  trip.vehiclePlate,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: AlmovaColors.champagneGold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${trip.serviceName} · ${trip.paymentMethod}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AlmovaColors.slateMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AlmovaFormatters.idr(displayPrice),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTripDetailSheet(BuildContext context, AlmovaTrip trip) {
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Bukti Perjalanan ${trip.id}',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    trip.status,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AlmovaColors.champagneGold,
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
              // Kotak Detail Mitra Driver, Plat Nomor & Kendaraan pada Bukti Perjalanan
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AlmovaColors.midnightNavy,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AlmovaColors.champagneGold.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: AlmovaColors.goldGradient,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.directions_car_filled_rounded,
                        size: 22,
                        color: AlmovaColors.obsidianBlack,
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
                                  trip.driverName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: AlmovaColors.skyInfo,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            trip.vehicleModel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AlmovaColors.obsidianBlack,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: AlmovaColors.champagneGold,
                          width: 1.2,
                        ),
                      ),
                      child: Text(
                        trip.vehiclePlate,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                          color: AlmovaColors.champagneGold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Nama Mitra Driver'),
                  Text(
                    trip.driverName,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Plat Nomor Kendaraan'),
                  Text(
                    trip.vehiclePlate,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AlmovaColors.goldDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Kategori Layanan'),
                  Text(
                    '${trip.serviceName} (${trip.fleetType})',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Metode Pembayaran'),
                  Text(
                    trip.paymentMethod,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Penilaian Kualitas'),
                  Text(
                    '★ ${trip.rating}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AlmovaColors.champagneGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Biaya Perjalanan',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    AlmovaFormatters.idr(trip.price),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AlmovaColors.champagneGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AlmovaGoldButton(
                label: 'Tutup Ringkasan',
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      },
    );
  }
}

