import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service client HTTP untuk berkomunikasi dengan Laravel Backend ALMOVA.
class AlmovaApiService {
  AlmovaApiService({
    this.baseUrl = 'https://demo.alfatihmeridian.com/api', // Menggunakan Cloudflared Tunnel ke Production / Staging
  });

  final String baseUrl;
  String? _authToken;

  void setToken(String? token) {
    _authToken = token;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  /// Login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200 && data['data'] != null) {
      _authToken = data['data']['token'] as String?;
    }
    return data;
  }

  /// Ambil profil user saat ini
  Future<Map<String, dynamic>> getUserProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/user'),
      headers: _headers,
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Ambil daftar layanan armada
  Future<List<dynamic>> getServices() async {
    final response = await http.get(
      Uri.parse('$baseUrl/services'),
      headers: _headers,
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['data'] as List<dynamic>?) ?? [];
  }

  /// Ambil riwayat perjalanan
  Future<List<dynamic>> getTrips({String? status}) async {
    final uri = Uri.parse('$baseUrl/trips').replace(
      queryParameters: status != null ? {'status': status} : null,
    );
    final response = await http.get(uri, headers: _headers);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['data'] as List<dynamic>?) ?? [];
  }

  /// Buat pesanan perjalanan baru
  Future<Map<String, dynamic>> createTrip({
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
    final response = await http.post(
      Uri.parse('$baseUrl/trips'),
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
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Ambil info saldo & transaksi dompet
  Future<Map<String, dynamic>> getWallet() async {
    final response = await http.get(
      Uri.parse('$baseUrl/wallet'),
      headers: _headers,
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Top up saldo ALMOVA Pay
  Future<Map<String, dynamic>> topUpWallet({
    required int amount,
    required String paymentMethod,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/wallet/topup'),
      headers: _headers,
      body: jsonEncode({
        'amount': amount,
        'payment_method': paymentMethod,
      }),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Ambil daftar notifikasi
  Future<List<dynamic>> getNotifications() async {
    final response = await http.get(
      Uri.parse('$baseUrl/notifications'),
      headers: _headers,
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['data'] as List<dynamic>?) ?? [];
  }
}

