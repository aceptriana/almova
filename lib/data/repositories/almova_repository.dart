import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../domain/models/almova_models.dart';

/// Repository penyedia data akun, armada, riwayat perjalanan, dan transaksi.
/// Terintegrasi dengan Laravel REST API via Cloudflared Tunnel: https://demo.alfatihmeridian.com/api
class AlmovaRepository {
  AlmovaRepository({
    this.apiBaseUrl = 'https://demo.alfatihmeridian.com/api',
  });

  final String apiBaseUrl;
  String? _authToken;

  void setAuthToken(String? token) {
    _authToken = token;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  /// Akun Demo Fallback
  final List<AlmovaUserAccount> defaultAccounts = const [
    AlmovaUserAccount(
      id: 'USR-CUST-01',
      fullName: 'Aditya Pratama',
      email: 'customer@almova.id',
      phone: '081288990011',
      password: 'password123',
      role: AlmovaRole.customer,
    ),
    AlmovaUserAccount(
      id: 'USR-DRIV-01',
      fullName: 'Hendra Wijaya',
      email: 'driver@almova.id',
      phone: '081377889922',
      password: 'password123',
      role: AlmovaRole.driver,
      vehiclePlate: 'B 1829 ALV',
      vehicleModel: 'Toyota Camry Executive',
    ),
  ];

  /// Portofolio Layanan ALMOVA (Fallback Offline / Instan)
  final List<AlmovaServiceCategory> services = const [
    AlmovaServiceCategory(
      id: 'regular',
      name: 'ALMOVA Regular',
      shortName: 'Regular',
      badge: 'Urban Daily',
      vehicleModel: 'Toyota Raize / Honda WR-V',
      description:
          'Mobilitas harian yang efisien, aman, dan nyaman untuk kebutuhan transportasi umum urban.',
      specs: 'Standar kebersihan tinggi · AC dingin · Pengemudi terverifikasi',
      price: 68000,
      eta: '3 mnt',
      seats: '4 kursi',
      icon: Icons.directions_car_filled_rounded,
      isElectric: false,
      isPremium: false,
    ),
    AlmovaServiceCategory(
      id: 'premium',
      name: 'ALMOVA Premium',
      shortName: 'Premium',
      badge: 'Executive Class',
      vehicleModel: 'Toyota Camry / Alphard Executive',
      description:
          'Pengalaman perjalanan dengan standar kendaraan dan pelayanan lebih tinggi untuk eksekutif dan perjalanan bisnis.',
      specs: 'Kabin ekstra senyap · Air mineral & Wi-Fi · Chauffeur protokol bisnis',
      price: 125000,
      eta: '5 mnt',
      seats: '4 kursi VIP',
      icon: Icons.diamond_rounded,
      isElectric: false,
      isPremium: true,
    ),
    AlmovaServiceCategory(
      id: 'electric',
      name: 'ALMOVA Electric',
      shortName: 'Electric',
      badge: 'Zero Emission EV',
      vehicleModel: 'Hyundai IONIQ 5 / BYD Seal EV',
      description:
          'Perjalanan ramah lingkungan menggunakan kendaraan listrik (EV) modern dan bebas emisi.',
      specs: '100% Battery Electric Vehicle · Perjalanan halus tanpa getaran mesin',
      price: 85000,
      eta: '4 mnt',
      seats: '4 kursi Eco',
      icon: Icons.eco_rounded,
      isElectric: true,
      isPremium: false,
    ),
  ];

  /// Lokasi populer Jakarta
  final List<String> popularJakartaLocations = const [
    'Jl. Sudirman No. 123, Jakarta',
    'Menara Sudirman, SCBD Jakarta',
    'Pacific Place Mall, Senayan',
    'Plaza Indonesia, Thamrin',
    'Grand Indonesia, Bundaran HI',
    'Stasiun Gambir, Jakarta Pusat',
    'Bandara Halim Perdanakusuma',
    'Bandara Soekarno-Hatta (CGK)',
    'Mega Kuningan Business District',
    'Kemang Village Residence, Jakarta Selatan',
    'Senayan City Mall, Jakarta Pusat',
    'Pondok Indah Mall (PIM 2), Jakarta Selatan',
  ];

  // -------------------------------------------------------------
  // REAL API INTEGRATION METHODS (Laravel Backend)
  // -------------------------------------------------------------

  /// 1. Login Real ke Laravel API
  Future<Map<String, dynamic>> loginApi({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/login'),
            headers: _headers,
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 8));

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 && data['data'] != null) {
        final token = data['data']['token'] as String?;
        setAuthToken(token);
      }
      return data;
    } catch (e) {
      return {'success': false, 'message': 'Koneksi API gagal: $e'};
    }
  }

  /// 2. Ambil Layanan Real dari Laravel API
  Future<List<AlmovaServiceCategory>> fetchServicesApi() async {
    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/services'), headers: _headers)
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final list = data['data'] as List<dynamic>?;
        if (list != null && list.isNotEmpty) {
          return list.map((item) {
            final isEl = item['is_electric'] == true || item['slug'] == 'electric';
            final isPr = item['is_premium'] == true || item['slug'] == 'premium';
            return AlmovaServiceCategory(
              id: item['slug'] ?? 'regular',
              name: item['name'] ?? 'ALMOVA Regular',
              shortName: item['short_name'] ?? 'Regular',
              badge: item['badge'] ?? 'Urban Daily',
              vehicleModel: item['vehicle_model'] ?? 'Toyota Raize',
              description: item['description'] ?? '',
              specs: item['specs'] ?? '',
              price: (item['price'] as num?)?.toInt() ?? 68000,
              eta: item['eta'] ?? '3 mnt',
              seats: item['seats'] ?? '4 kursi',
              icon: isPr
                  ? Icons.diamond_rounded
                  : (isEl ? Icons.eco_rounded : Icons.directions_car_filled_rounded),
              isElectric: isEl,
              isPremium: isPr,
            );
          }).toList();
        }
      }
    } catch (_) {}
    return services; // Fallback jika offline
  }

  /// 3. Ambil Riwayat Perjalanan Real dari Laravel API
  Future<List<AlmovaTrip>> fetchTripsApi() async {
    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/trips'), headers: _headers)
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final list = data['data'] as List<dynamic>?;
        if (list != null && list.isNotEmpty) {
          return list.map((item) {
            return AlmovaTrip(
              id: item['trip_code'] ?? 'ALV-0000',
              dateLabel: item['date_label'] ?? 'Hari ini',
              pickup: item['pickup_address'] ?? '-',
              destination: item['destination_address'] ?? '-',
              serviceName: item['service_name'] ?? 'ALMOVA Regular',
              fleetType: item['fleet_type'] ?? 'Armada Mitra',
              price: (item['price'] as num?)?.toInt() ?? 68000,
              status: item['status'] ?? 'Selesai',
              rating: item['rating']?.toString() ?? '5.0',
              driverName: item['driver_name'] ?? 'Mitra Driver',
              vehiclePlate: item['vehicle_plate'] ?? 'B 1829 ALV',
              vehicleModel: item['vehicle_model'] ?? 'Toyota Executive',
              paymentMethod: item['payment_method'] ?? 'ALMOVA Pay',
            );
          }).toList();
        }
      }
    } catch (_) {}
    return getInitialTripHistory();
  }

  /// 4. Kirim Booking Perjalanan Real ke Laravel API
  Future<Map<String, dynamic>> createBookingApi({
    required String pickupAddress,
    required String destinationAddress,
    required String serviceName,
    required String paymentMethod,
    required int price,
    double? pickupLat,
    double? pickupLng,
    double? destinationLat,
    double? destinationLng,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/trips'),
            headers: _headers,
            body: jsonEncode({
              'pickup_address': pickupAddress,
              'destination_address': destinationAddress,
              'service_name': serviceName,
              'payment_method': paymentMethod,
              'price': price,
              'pickup_lat': pickupLat,
              'pickup_lng': pickupLng,
              'destination_lat': destinationLat,
              'destination_lng': destinationLng,
            }),
          )
          .timeout(const Duration(seconds: 8));

      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke API backend: $e'};
    }
  }

  /// 5. Ambil Info Dompet Real
  Future<Map<String, dynamic>?> fetchWalletApi() async {
    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/wallet'), headers: _headers)
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  /// Riwayat perjalanan awal (Fallback)
  List<AlmovaTrip> getInitialTripHistory() => [
        const AlmovaTrip(
          id: 'ALV-8821',
          dateLabel: 'Hari ini · 09.15',
          pickup: 'Menara Sudirman, SCBD Jakarta',
          destination: 'Pacific Place Mall, Senayan',
          serviceName: 'ALMOVA Premium',
          fleetType: 'Armada Eksekutif',
          price: 125000,
          status: 'Selesai',
          rating: '5.0',
          driverName: 'Hendra Wijaya',
          vehiclePlate: 'B 1829 ALV',
          vehicleModel: 'Toyota Alphard Executive · Hitam Metalik',
          paymentMethod: 'ALMOVA Pay',
        ),
        const AlmovaTrip(
          id: 'ALV-8790',
          dateLabel: 'Kemarin · 18.20',
          pickup: 'Plaza Indonesia, Thamrin',
          destination: 'Kemang Village Residence',
          serviceName: 'ALMOVA Electric',
          fleetType: 'Armada EV',
          price: 85000,
          status: 'Selesai',
          rating: '4.9',
          driverName: 'Rizky Pratama',
          vehiclePlate: 'B 2045 EVX',
          vehicleModel: 'Hyundai IONIQ 5 Signature · Midnight Black',
          paymentMethod: 'QRIS Instan',
        ),
        const AlmovaTrip(
          id: 'ALV-8742',
          dateLabel: '3 hari lalu · 08.05',
          pickup: 'Apartemen Senopati Suites',
          destination: 'Mega Kuningan Business District',
          serviceName: 'ALMOVA Regular',
          fleetType: 'Armada Urban',
          price: 68000,
          status: 'Selesai',
          rating: '5.0',
          driverName: 'Budi Santoso',
          vehiclePlate: 'B 1492 ALM',
          vehicleModel: 'Toyota Raize GR Sport · Obsidian Black',
          paymentMethod: 'Tunai (Cash)',
        ),
      ];

  List<WalletTransaction> getInitialCustomerTransactions() => [
        const WalletTransaction(
          label: 'Perjalanan ALMOVA Premium (ALV-8821)',
          amount: -125000,
          timeLabel: 'Hari ini · 09.15',
        ),
        const WalletTransaction(
          label: 'Top Up ALMOVA Pay via BCA Virtual Account',
          amount: 500000,
          timeLabel: 'Kemarin · 10.00',
        ),
      ];

  List<WalletTransaction> getInitialDriverTransactions() => [
        const WalletTransaction(
          label: 'Komisi Perjalanan Selesai (ALV-8821)',
          amount: 106250,
          timeLabel: 'Hari ini · 09.15',
        ),
      ];

  final List<AlmovaNotification> notifications = const [
    AlmovaNotification(
      title: 'Diskon 20% Akhir Pekan',
      description:
          'Nikmati kenyamanan ALMOVA Premium dengan diskon 20% untuk rute bandara & SCBD.',
      icon: Icons.local_offer_rounded,
      targetTabIndex: 1,
    ),
  ];
}
