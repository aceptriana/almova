import 'package:flutter/material.dart';
import '../theme/almova_theme.dart';

/// Komponen Logo Resmi ALMOVA menggunakan aset `almova.png`.
///
/// Mendukung dua mode tampilan:
/// - `withContainer = true` (default untuk AppBar/icon kecil): Menampilkan logo
///   di dalam perisai persegi Midnight Navy bertepi Champagne Gold.
/// - `withContainer = false` (untuk Hero Header Login/Daftar): Menampilkan
///   gambar logo emas 3D langsung secara proporsional.
class AlmovaBrandLogo extends StatelessWidget {
  const AlmovaBrandLogo({
    super.key,
    this.size = 36,
    this.withContainer = true,
  });

  final double size;
  final bool withContainer;

  @override
  Widget build(BuildContext context) {
    final imageWidget = Image.asset(
      'almova.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) {
        return CustomPaint(
          size: Size(size, size),
          painter: _FallbackChevronLogoPainter(),
        );
      },
    );

    if (!withContainer) {
      return Semantics(
        label: 'Logo Resmi ALMOVA',
        child: SizedBox(
          width: size,
          height: size * 0.76,
          child: imageWidget,
        ),
      );
    }

    return Semantics(
      label: 'Logo Resmi ALMOVA',
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.14),
        decoration: BoxDecoration(
          color: AlmovaColors.midnightNavy,
          borderRadius: BorderRadius.circular(size * 0.28),
          border: Border.all(
            color: AlmovaColors.champagneGold.withValues(alpha: 0.55),
            width: 1.2,
          ),
        ),
        child: imageWidget,
      ),
    );
  }
}

class _FallbackChevronLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFF6DC9F),
          Color(0xFFD6B06A),
          Color(0xFF9E7632),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;

    final topWing = Path()
      ..moveTo(w * 0.50, h * 0.05)
      ..lineTo(w * 0.90, h * 0.84)
      ..lineTo(w * 0.50, h * 0.42)
      ..lineTo(w * 0.10, h * 0.84)
      ..close();
    canvas.drawPath(topWing, paint);

    final bottomWing = Path()
      ..moveTo(w * 0.50, h * 0.55)
      ..lineTo(w * 0.94, h * 0.92)
      ..lineTo(w * 0.50, h * 0.69)
      ..lineTo(w * 0.06, h * 0.92)
      ..close();
    canvas.drawPath(bottomWing, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
