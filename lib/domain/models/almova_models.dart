import 'package:flutter/material.dart';

/// Enumerasi peran akun pengguna aplikasi ALMOVA (Customer vs Driver).
enum AlmovaRole {
  customer(
    'Customer',
    'Pelanggan Prioritas ALMOVA · Jakarta',
    'Pesan perjalanan nyaman, transparan, dan terukur.',
  ),
  driver(
    'Driver',
    'Mitra Pengemudi Terverifikasi · Jakarta',
    'Terima order perjalanan dan kelola pendapatan mitra.',
  );

  const AlmovaRole(this.label, this.subtitle, this.roleDescription);
  final String label;
  final String subtitle;
  final String roleDescription;

  bool get isDriver => this == AlmovaRole.driver;
}

/// Model akun pengguna untuk autentikasi Login & Daftar.
class AlmovaUserAccount {
  const AlmovaUserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    this.vehiclePlate = 'B 1829 ALV',
    this.vehicleModel = 'Toyota Camry / Raize',
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String password;
  final AlmovaRole role;
  final String vehiclePlate;
  final String vehicleModel;

  AlmovaUserAccount copyWith({
    String? fullName,
    String? phone,
    String? vehiclePlate,
    String? vehicleModel,
  }) {
    return AlmovaUserAccount(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      password: password,
      role: role,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      vehicleModel: vehicleModel ?? this.vehicleModel,
    );
  }
}

/// Kategori akun perjalanan pelanggan (Personal vs Corporate).
enum RiderAccountType {
  personal('Personal', 'ALMOVA Pay Pribadi'),
  corporate('Corporate Account', 'Corporate Billing (B2B)');

  const RiderAccountType(this.label, this.billingLabel);
  final String label;
  final String billingLabel;
}

/// Metode Pembayaran Perjalanan Pelanggan (ALMOVA Pay, QRIS, Tunai / Cash).
enum AlmovaPaymentMethod {
  almovaPay(
    'ALMOVA Pay',
    'Potong saldo dompet digital otomatis',
    Icons.account_balance_wallet_rounded,
  ),
  qris(
    'QRIS Instan',
    'Scan kode QRIS semua bank & e-wallet',
    Icons.qr_code_scanner_rounded,
  ),
  cash(
    'Tunai (Cash)',
    'Bayar tunai langsung ke Mitra Driver',
    Icons.payments_rounded,
  );

  const AlmovaPaymentMethod(this.label, this.subtitle, this.icon);
  final String label;
  final String subtitle;
  final IconData icon;
}

/// Model kategori layanan ALMOVA (Regular, Premium, Electric).
class AlmovaServiceCategory {
  const AlmovaServiceCategory({
    required this.id,
    required this.name,
    required this.shortName,
    required this.badge,
    required this.vehicleModel,
    required this.description,
    required this.specs,
    required this.price,
    required this.eta,
    required this.seats,
    required this.icon,
    required this.isElectric,
    required this.isPremium,
  });

  final String id;
  final String name;
  final String shortName;
  final String badge;
  final String vehicleModel;
  final String description;
  final String specs;
  final int price;
  final String eta;
  final String seats;
  final IconData icon;
  final bool isElectric;
  final bool isPremium;
}

/// Model perjalanan aktif maupun riwayat perjalanan.
class AlmovaTrip {
  const AlmovaTrip({
    required this.id,
    required this.dateLabel,
    required this.pickup,
    required this.destination,
    required this.serviceName,
    required this.fleetType,
    required this.price,
    required this.status,
    required this.rating,
    this.driverName = 'Hendra Wijaya',
    this.vehiclePlate = 'B 1829 ALV',
    this.vehicleModel = 'Toyota Camry Executive',
    this.paymentMethod = 'ALMOVA Pay',
    this.initiatedByRole = AlmovaRole.customer,
  });

  final String id;
  final String dateLabel;
  final String pickup;
  final String destination;
  final String serviceName;
  final String fleetType;
  final int price;
  final String status; // 'Selesai' | 'Dibatalkan' | 'Aktif'
  final String rating;
  final String driverName;
  final String vehiclePlate;
  final String vehicleModel;
  final String paymentMethod;
  final AlmovaRole initiatedByRole;
}

/// Model transaksi dompet digital ALMOVA Pay & Dompet Mitra.
class WalletTransaction {
  const WalletTransaction({
    required this.label,
    required this.amount,
    required this.timeLabel,
  });

  final String label;
  final int amount;
  final String timeLabel;

  bool get isCredit => amount > 0;
}

/// Model item notifikasi aplikasi.
class AlmovaNotification {
  const AlmovaNotification({
    required this.title,
    required this.description,
    required this.icon,
    required this.targetTabIndex,
  });

  final String title;
  final String description;
  final IconData icon;
  final int targetTabIndex;
}
