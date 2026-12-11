import 'package:flutter/material.dart';

/// Sistem Desain & Palet Warna Resmi ALMOVA (Bab 2 Brand Identity).
///
/// Palet warna resmi:
/// - Midnight Navy: `#0B1216`
/// - Champagne Gold: `#D6B06A`
/// - Black: `#05070A`
/// - White: `#FFFFFF`
class AlmovaColors {
  AlmovaColors._();

  static const Color midnightNavy = Color(0xFF0B1216);
  static const Color navySurface = Color(0xFF121C22);
  static const Color navyCard = Color(0xFF17232B);
  static const Color champagneGold = Color(0xFFD6B06A);
  static const Color goldLight = Color(0xFFE8CBA0);
  static const Color goldDark = Color(0xFF9E7632);
  static const Color obsidianBlack = Color(0xFF05070A);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFF6F7F9);
  static const Color lightBorder = Color(0xFFE5E9F0);
  static const Color slateMuted = Color(0xFF64748B);
  static const Color slateLight = Color(0xFF94A3B8);
  static const Color emeraldSuccess = Color(0xFF10B981);
  static const Color roseDanger = Color(0xFFF43F5E);
  static const Color skyInfo = Color(0xFF38BDF8);

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE5C687),
      Color(0xFFD6B06A),
      Color(0xFFB98E46),
    ],
  );

  static const LinearGradient navyLuxuryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0B1216),
      Color(0xFF132029),
      Color(0xFF05070A),
    ],
  );
}

/// Utilitas pemformatan mata uang Rupiah Indonesia.
class AlmovaFormatters {
  AlmovaFormatters._();

  static String idr(int amount) {
    final absValue = amount.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < absValue.length; i++) {
      if (i > 0 && (absValue.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(absValue[i]);
    }
    return 'Rp $buffer';
  }
}

/// Konfigurasi Tema Material 3 untuk Mode Terang (Customer) dan Gelap (Driver & Admin).
class AlmovaTheme {
  AlmovaTheme._();

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AlmovaColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: AlmovaColors.midnightNavy,
        secondary: AlmovaColors.champagneGold,
        surface: AlmovaColors.pureWhite,
        onPrimary: AlmovaColors.pureWhite,
        onSecondary: AlmovaColors.obsidianBlack,
        onSurface: AlmovaColors.midnightNavy,
      ),
      cardTheme: CardThemeData(
        color: AlmovaColors.pureWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AlmovaColors.lightBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDCE2EA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDCE2EA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AlmovaColors.champagneGold, width: 1.8),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AlmovaColors.midnightNavy,
      colorScheme: const ColorScheme.dark(
        primary: AlmovaColors.champagneGold,
        secondary: AlmovaColors.goldLight,
        surface: AlmovaColors.navySurface,
        onPrimary: AlmovaColors.obsidianBlack,
        onSecondary: AlmovaColors.obsidianBlack,
        onSurface: AlmovaColors.pureWhite,
      ),
      cardTheme: CardThemeData(
        color: AlmovaColors.navySurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AlmovaColors.champagneGold.withValues(alpha: 0.14)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AlmovaColors.navyCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF263540)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF263540)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AlmovaColors.champagneGold, width: 1.8),
        ),
      ),
    );
  }
}

