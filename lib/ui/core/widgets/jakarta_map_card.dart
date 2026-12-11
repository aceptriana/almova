import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../theme/almova_theme.dart';

/// Layer Peta OpenStreetMap Resmi (`tile.openstreetmap.org`) yang 100% gratis
/// tanpa perlu API Key dan tidak pernah memunculkan watermark "API KEY REQUIRED",
/// diberi filter warna Midnight Navy Luxury agar tampil keren & elegan.
class AlmovaFreeDarkTileLayer extends StatelessWidget {
  const AlmovaFreeDarkTileLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        -0.24, -0.48, -0.16, 0, 56, // Red
        -0.19, -0.40, -0.14, 0, 68, // Green
        -0.12, -0.30, -0.10, 0, 88, // Blue
        0, 0, 0, 1, 0, // Alpha
      ]),
      child: TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'id.almova.mobile',
        maxNativeZoom: 19,
      ),
    );
  }
}

/// Layer dasar + Peta OpenStreetMap Gratis (`FlutterMap` + OSM Resmi)
/// dengan visual jalan raya, sungai, dan label distrik Jakarta (SCBD, Sudirman, Senayan,
/// Thamrin, Kuningan) sehingga peta selalu tampil keren, gelap mewah (*Midnight Navy*),
/// dan tidak pernah terlihat abu-abu polos meskipun tile jaringan sedang memuat.
class AlmovaLuxuryMapBackground extends StatelessWidget {
  const AlmovaLuxuryMapBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _JakartaLuxuryCityGridPainter(),
      child: const SizedBox.expand(),
    );
  }
}

/// Kartu Peta Interaktif Jakarta menggunakan `FlutterMap` (OpenStreetMap Gratis)
/// dipadukan dengan jaringan jalan utama Jakarta (Sudirman, SCBD, Senayan, Thamrin).
class JakartaMapCard extends StatelessWidget {
  const JakartaMapCard({
    super.key,
    this.height = 220,
    this.statusLabel = 'Pasar Awal: Jakarta, Indonesia',
    this.distanceInfo = '6,4 km · 18 menit',
  });

  final double height;
  final String statusLabel;
  final String distanceInfo;

  @override
  Widget build(BuildContext context) {
    const pickupPt = LatLng(-6.2246, 106.8096); // SCBD / Sudirman
    const carPt = LatLng(-6.2155, 106.8165); // Bendungan Hilir / Sudirman
    const destPt = LatLng(-6.1985, 106.8225); // Bundaran HI / Thamrin

    return Semantics(
      label: 'Visualisasi Peta Operasional Jakarta ALMOVA, $statusLabel',
      child: Container(
        height: height,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF0B131B),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AlmovaColors.champagneGold.withValues(alpha: 0.35),
          ),
        ),
        child: Stack(
          children: [
            // 1. Base Vector Dark Map Jakarta (selalu tajam & tidak pernah abu-abu kosong)
            const Positioned.fill(
              child: AlmovaLuxuryMapBackground(),
            ),
            // 2. Real Interactive Free Map (CARTO Dark Matter / OpenStreetMap)
            Positioned.fill(
              child: FlutterMap(
                options: const MapOptions(
                  initialCenter: LatLng(-6.2125, 106.8160),
                  initialZoom: 13.6,
                  backgroundColor: Colors.transparent,
                ),
                children: [
                  const AlmovaFreeDarkTileLayer(),
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: const [
                          pickupPt,
                          LatLng(-6.2202, 106.8138),
                          carPt,
                          LatLng(-6.2070, 106.8198),
                          destPt,
                        ],
                        strokeWidth: 4.5,
                        color: AlmovaColors.champagneGold,
                        borderStrokeWidth: 1.8,
                        borderColor: AlmovaColors.obsidianBlack,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: pickupPt,
                        width: 24,
                        height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AlmovaColors.skyInfo,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                        ),
                      ),
                      Marker(
                        point: carPt,
                        width: 30,
                        height: 30,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AlmovaColors.obsidianBlack,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AlmovaColors.champagneGold,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.directions_car_filled_rounded,
                            size: 15,
                            color: AlmovaColors.champagneGold,
                          ),
                        ),
                      ),
                      Marker(
                        point: destPt,
                        width: 26,
                        height: 26,
                        child: Container(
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
                            size: 13,
                            color: AlmovaColors.obsidianBlack,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Label wilayah kiri atas
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: AlmovaColors.obsidianBlack.withValues(alpha: 0.88),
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
                      statusLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Label telemetri kiri bawah
            Positioned(
              bottom: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AlmovaColors.obsidianBlack.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'OpenStreetMap Live · Estimasi Akurat',
                  style: TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            // Estimasi jarak & waktu kanan bawah
            Positioned(
              bottom: 12,
              right: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AlmovaColors.midnightNavy.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AlmovaColors.champagneGold.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  distanceInfo,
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
      ),
    );
  }
}

/// Painter Jaringan Jalan Raya, Blok Gedung, Sungai, & Nama Kawasan Jakarta
/// dalam tema Midnight Navy Luxury. Menjamin peta selalu terlihat berkelas & hidup.
class _JakartaLuxuryCityGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Latar Belakang Midnight Navy Gelap
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0A1219),
          Color(0xFF0F1B26),
          Color(0xFF091017),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // 2. Blok Kawasan & Taman Kota Halus
    final parkPaint = Paint()
      ..color = const Color(0xFF0E2422).withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.58, w * 0.22, h * 0.28),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.68, h * 0.14, w * 0.24, h * 0.22),
        const Radius.circular(12),
      ),
      parkPaint,
    );

    // 3. Aliran Kanal / Sungai Banjir Kanal Barat
    final riverPath = Path()
      ..moveTo(0, h * 0.28)
      ..quadraticBezierTo(w * 0.35, h * 0.36, w * 0.58, h * 0.18)
      ..quadraticBezierTo(w * 0.78, h * 0.04, w, h * 0.12);
    canvas.drawPath(
      riverPath,
      Paint()
        ..color = const Color(0xFF102A3F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );

    // 4. Jaringan Jalan Lingkungan (Grid Diagonal Jakarta)
    final minorRoadPaint = Paint()
      ..color = const Color(0xFF172836)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    const step = 36.0;
    for (double x = -40; x < w + 60; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + 28, h), minorRoadPaint);
    }
    for (double y = -20; y < h + 60; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y - 22), minorRoadPaint);
    }

    // 5. Jalan Arteri Sekunder (Kuningan, Senopati, Rasuna Said)
    final secondaryRoadPaint = Paint()
      ..color = const Color(0xFF1E3446)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;

    final secRoad1 = Path()
      ..moveTo(0, h * 0.62)
      ..quadraticBezierTo(w * 0.45, h * 0.56, w, h * 0.68);
    canvas.drawPath(secRoad1, secondaryRoadPaint);

    final secRoad2 = Path()
      ..moveTo(w * 0.22, 0)
      ..lineTo(w * 0.44, h)
      ..moveTo(w * 0.76, 0)
      ..lineTo(w * 0.64, h);
    canvas.drawPath(secRoad2, secondaryRoadPaint);

    // 6. Jalan Protokol Utama (Jl. Jend. Sudirman - MH Thamrin - Gatot Subroto)
    final arterialCasingPaint = Paint()
      ..color = const Color(0xFF080E14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final arterialCorePaint = Paint()
      ..color = const Color(0xFF274257)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final sudirmanPath = Path()
      ..moveTo(w * 0.18, h + 10)
      ..quadraticBezierTo(w * 0.46, h * 0.52, w * 0.68, -10);

    final gatsuPath = Path()
      ..moveTo(-10, h * 0.84)
      ..quadraticBezierTo(w * 0.44, h * 0.54, w + 10, h * 0.26);

    canvas.drawPath(sudirmanPath, arterialCasingPaint);
    canvas.drawPath(gatsuPath, arterialCasingPaint);
    canvas.drawPath(sudirmanPath, arterialCorePaint);
    canvas.drawPath(gatsuPath, arterialCorePaint);

    // 7. Lingkaran Simpang Semanggi / Bundaran HI
    final junctionCenter = Offset(w * 0.47, h * 0.52);
    canvas.drawCircle(
      junctionCenter,
      16,
      Paint()
        ..color = const Color(0xFF2B4960)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    // 8. Label Distrik Peta Jakarta (Watermark Tipografi Peta)
    _drawMapLabel(canvas, 'THAMRIN · BUNDARAN HI', Offset(w * 0.54, h * 0.16));
    _drawMapLabel(canvas, 'JL. JEND. SUDIRMAN', Offset(w * 0.26, h * 0.36));
    _drawMapLabel(canvas, 'SCBD · SEMANGGI', Offset(w * 0.53, h * 0.56));
    _drawMapLabel(canvas, 'SENAYAN · GBK', Offset(w * 0.12, h * 0.68));
    _drawMapLabel(canvas, 'MEGA KUNINGAN', Offset(w * 0.68, h * 0.76));
  }

  void _drawMapLabel(Canvas canvas, String text, Offset pos) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: const Color(0xFF94A3B8).withValues(alpha: 0.38),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Widget penampil rute Penjemputan -> Tujuan yang rapi dan konsisten.
class RouteTimelineView extends StatelessWidget {
  const RouteTimelineView({
    super.key,
    required this.pickup,
    required this.destination,
  });

  final String pickup;
  final String destination;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? AlmovaColors.slateLight : AlmovaColors.slateMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 3),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AlmovaColors.skyInfo, width: 3.2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PENJEMPUTAN · JAKARTA',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: subColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    pickup,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AlmovaColors.midnightNavy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 6, top: 2, bottom: 2),
          child: Container(
            width: 1.5,
            height: 16,
            color: subColor.withValues(alpha: 0.35),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 3),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AlmovaColors.obsidianBlack,
                shape: BoxShape.circle,
                border: Border.all(color: AlmovaColors.champagneGold, width: 3.2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TUJUAN PERJALANAN',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: subColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    destination,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AlmovaColors.midnightNavy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Tombol utama beraksen Champagne Gold sesuai pedoman brand ALMOVA.
class AlmovaGoldButton extends StatelessWidget {
  const AlmovaGoldButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AlmovaColors.goldGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AlmovaColors.champagneGold.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: AlmovaColors.obsidianBlack,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, size: 18, color: AlmovaColors.obsidianBlack),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

