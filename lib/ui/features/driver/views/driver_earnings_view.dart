import 'package:flutter/material.dart';
import '../../../core/theme/almova_theme.dart';
import '../../../core/widgets/jakarta_map_card.dart';
import '../../shell/view_models/almova_view_model.dart';

/// Halaman Rincian Pendapatan & Performa Mitra Pengemudi (Driver Earnings Tab).
class DriverEarningsView extends StatelessWidget {
  const DriverEarningsView({
    super.key,
    required this.viewModel,
    required this.onOpenWalletSheet,
  });

  final AlmovaViewModel viewModel;
  final VoidCallback onOpenWalletSheet;

  static const List<(String, double)> _weeklyData = [
    ('Sen', 0.52),
    ('Sel', 0.74),
    ('Rab', 0.61),
    ('Kam', 0.88),
    ('Jum', 0.70),
    ('Sab', 0.96),
    ('Min', 0.84),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Pendapatan Mingguan Mitra
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AlmovaColors.goldGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AlmovaColors.champagneGold.withValues(alpha: 0.2),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Pendapatan Mitra Minggu Ini',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF332610),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Rp 3.420.000',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AlmovaColors.obsidianBlack,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AlmovaColors.obsidianBlack.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '↑ 16,8% dibanding minggu lalu · 48 Perjalanan Selesai',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: AlmovaColors.obsidianBlack,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Grafik Batang Aktivitas Mingguan
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Grafik Aktivitas Mingguan Jakarta',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 135,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: _weeklyData.map((entry) {
                        final isPeak = entry.$1 == 'Sab';
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: FractionallySizedBox(
                                      heightFactor: entry.$2,
                                      widthFactor: 0.72,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: isPeak
                                              ? AlmovaColors.champagneGold
                                              : AlmovaColors.champagneGold
                                                  .withValues(alpha: 0.28),
                                          borderRadius:
                                              const BorderRadius.vertical(
                                            top: Radius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  entry.$1,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: isPeak
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isPeak
                                        ? AlmovaColors.champagneGold
                                        : AlmovaColors.slateLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Rincian Pembagian Pendapatan Bersih Mitra
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rincian Pendapatan Transparan',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _earningRow('Tarif Perjalanan Kotor', 'Rp 3.950.000'),
                  const SizedBox(height: 10),
                  _earningRow(
                    'Biaya Layanan Platform (20%)',
                    '- Rp 790.000',
                    valueColor: AlmovaColors.roseDanger,
                  ),
                  const SizedBox(height: 10),
                  _earningRow(
                    'Bonus Kualitas & Insentif Harian',
                    '+ Rp 260.000',
                    valueColor: AlmovaColors.emeraldSuccess,
                  ),
                  const Divider(height: 24, color: Colors.white12),
                  _earningRow(
                    'Pendapatan Bersih Diterima Mitra',
                    'Rp 3.420.000',
                    valueColor: AlmovaColors.champagneGold,
                    isBold: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          AlmovaGoldButton(
            label:
                'Buka Dompet Mitra (${AlmovaFormatters.idr(viewModel.driverBalance)})',
            icon: Icons.account_balance_wallet_rounded,
            onPressed: onOpenWalletSheet,
          ),
        ],
      ),
    );
  }

  Widget _earningRow(
    String label,
    String value, {
    Color valueColor = Colors.white,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 12.5 : 11.5,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
            color: isBold ? Colors.white : AlmovaColors.slateLight,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 14 : 12,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

