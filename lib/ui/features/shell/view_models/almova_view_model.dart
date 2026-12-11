import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../../../../data/repositories/almova_repository.dart';
import '../../../../domain/models/almova_models.dart';

/// Tahapan layar utama aplikasi ALMOVA:
/// 1. `welcomeSplitScreen`: Layar awal terbelah dua (Split Screen) untuk memilih
///    portal **Customer** atau **Driver** beserta animasi branding.
/// 2. `authScreen`: Halaman **Masuk (Login)** atau **Daftar (Register)** sesuai peran.
/// 3. `authenticatedDashboard`: Dashboard utama (Customer App atau Driver App).
enum AppNavigationStage {
  welcomeSplitScreen,
  authScreen,
  authenticatedDashboard,
}

/// ViewModel utama pengelola state aplikasi ALMOVA (Clean MVVM Architecture).
class AlmovaViewModel extends ChangeNotifier {
  AlmovaViewModel({required AlmovaRepository repository})
      : _repository = repository,
        _tripHistory = repository.getInitialTripHistory(),
        _customerTransactions = repository.getInitialCustomerTransactions(),
        _driverTransactions = repository.getInitialDriverTransactions();

  final AlmovaRepository _repository;
  List<AlmovaUserAccount>? _registeredAccounts;

  List<AlmovaUserAccount> get _accounts {
    return _registeredAccounts ??=
        List<AlmovaUserAccount>.from(_repository.defaultAccounts);
  }

  // Stage Navigasi & Autentikasi (Langsung ke Halaman Login / Daftar tanpa Split Screen)
  AppNavigationStage? _stage;
  AppNavigationStage get stage => _stage ??= AppNavigationStage.authScreen;

  AlmovaRole? _selectedAuthRole;
  AlmovaRole get selectedAuthRole => _selectedAuthRole ??= AlmovaRole.customer;

  bool? _isRegisterMode;
  bool get isRegisterMode => _isRegisterMode ??= false;

  AlmovaUserAccount? _currentUser;
  AlmovaUserAccount? get currentUser => _currentUser;

  AlmovaRole get currentRole => _currentUser?.role ?? selectedAuthRole;

  List<AlmovaUserAccount> get demoAccounts => List.unmodifiable(_accounts);

  // Navigasi Bottom Tab pada Dashboard (0: Beranda, 1: Pesan/Pendapatan, 2: Riwayat, 3: Profil)
  int _selectedTabIndex = 0;
  int get selectedTabIndex => _selectedTabIndex;

  // State Pemesanan Pelanggan
  String _selectedServiceId = 'regular';
  String get selectedServiceId => _selectedServiceId;

  AlmovaServiceCategory get selectedService => _repository.services.firstWhere(
        (s) => s.id == _selectedServiceId,
        orElse: () => _repository.services.first,
      );

  List<AlmovaServiceCategory> get services => _repository.services;
  List<String> get popularLocations => _repository.popularJakartaLocations;
  List<AlmovaNotification> get notifications => _repository.notifications;

  RiderAccountType _riderAccountType = RiderAccountType.personal;
  RiderAccountType get riderAccountType => _riderAccountType;

  AlmovaPaymentMethod? _selectedPaymentMethod;
  AlmovaPaymentMethod get selectedPaymentMethod =>
      _selectedPaymentMethod ??= AlmovaPaymentMethod.almovaPay;

  void selectPaymentMethod(AlmovaPaymentMethod method) {
    _selectedPaymentMethod = method;
    notifyListeners();
  }

  String _pickup = 'Jl. Sudirman No. 123, Jakarta';
  String get pickup => _pickup;

  String _destination = 'Pacific Place Mall, Senayan';
  String get destination => _destination;

  String _activePromoCode = '';
  String get activePromoCode => _activePromoCode;

  // State Mitra Driver
  bool _isDriverOnline = true;
  bool get isDriverOnline => _isDriverOnline;

  bool _isIncomingOrderAvailable = true;
  bool get isIncomingOrderAvailable => _isIncomingOrderAvailable;

  // Saldo Dompet Digital (ALMOVA Pay & Dompet Mitra)
  int _customerBalance = 450000;
  int get customerBalance => _customerBalance;

  int _driverBalance = 1240000;
  int get driverBalance => _driverBalance;

  int get activeRoleBalance =>
      currentRole.isDriver ? _driverBalance : _customerBalance;

  // Perjalanan Aktif & Riwayat
  AlmovaTrip? _activeTrip;
  AlmovaTrip? get activeTrip => _activeTrip;

  String _historyFilter = 'Semua';
  String get historyFilter => _historyFilter;

  final List<AlmovaTrip> _tripHistory;
  List<AlmovaTrip> get filteredTripHistory {
    if (_historyFilter == 'Semua') return List.unmodifiable(_tripHistory);
    return _tripHistory.where((t) => t.status == _historyFilter).toList();
  }

  final List<WalletTransaction> _customerTransactions;
  final List<WalletTransaction> _driverTransactions;

  List<WalletTransaction> get activeRoleTransactions => currentRole.isDriver
      ? List.unmodifiable(_driverTransactions)
      : List.unmodifiable(_customerTransactions);

  // Preferensi, Izin Lokasi GPS & Notifikasi
  bool _notificationsRead = false;
  bool get notificationsRead => _notificationsRead;

  bool? _tripAlertsEnabled;
  bool get tripAlertsEnabled => _tripAlertsEnabled ??= true;

  bool? _locationPermissionGranted;
  bool get locationPermissionGranted => _locationPermissionGranted ??= false;

  bool? _notificationPermissionGranted;
  bool get notificationPermissionGranted =>
      _notificationPermissionGranted ??= false;

  String? _detectedCurrentAddress;
  String get detectedCurrentAddress =>
      _detectedCurrentAddress ??= 'Jl. Jend. Sudirman Kav. 52-53 (SCBD), Jakarta';

  String get currentProfileName =>
      _currentUser?.fullName ??
      (currentRole.isDriver ? 'Hendra Wijaya' : 'Aditya Pratama');

  String get currentEmail =>
      _currentUser?.email ??
      (currentRole.isDriver ? 'driver@almova.id' : 'customer@almova.id');

  String get currentPhone => _currentUser?.phone ?? '081288990011';

  String get currentVehiclePlate => _currentUser?.vehiclePlate ?? 'B 1829 ALV';

  /// Menghitung estimasi biaya transparan setelah diskon promo (maks Rp20.000).
  int get discountAmount {
    if (_activePromoCode.isEmpty) return 0;
    final rawDiscount = (selectedService.price * 0.20).round();
    return rawDiscount > 20000 ? 20000 : rawDiscount;
  }

  int get totalEstimatedPrice => selectedService.price - discountAmount;

  // ===========================================================================
  // AUTH & SPLIT-SCREEN NAVIGATION ACTIONS
  // ===========================================================================

  /// Dari Split Screen awal, pengguna memilih portal Customer atau Driver.
  void openAuthFromSplitScreen(AlmovaRole role, {bool register = false}) {
    _selectedAuthRole = role;
    _isRegisterMode = register;
    _stage = AppNavigationStage.authScreen;
    notifyListeners();
  }

  /// Kembali ke Split Screen awal.
  void backToWelcomeSplitScreen() {
    _stage = AppNavigationStage.welcomeSplitScreen;
    notifyListeners();
  }

  /// Mengubah tab peran (Customer / Driver) pada layar Login/Daftar.
  void setAuthRole(AlmovaRole role) {
    _selectedAuthRole = role;
    notifyListeners();
  }

  /// Beralih antara form Masuk (Login) dan Daftar (Register).
  void toggleAuthMode(bool isRegister) {
    _isRegisterMode = isRegister;
    notifyListeners();
  }

  /// Login instan menggunakan salah satu dari 2 akun demo (Customer atau Driver).
  void quickLoginWithDemoAccount(AlmovaRole role) {
    final account = _accounts.firstWhere(
      (a) => a.role == role,
      orElse: () => _accounts.first,
    );
    _currentUser = account;
    _selectedAuthRole = role;
    _selectedTabIndex = 0;
    _stage = AppNavigationStage.authenticatedDashboard;
    notifyListeners();
  }

  /// Proses Login manual dengan validasi email/nomor telepon dan password.
  String? login({
    required String email,
    required String password,
  }) {
    final cleanInput = email.trim().toLowerCase();
    if (cleanInput.isEmpty || cleanInput.length < 4) {
      return 'Masukkan email atau nomor telepon yang valid.';
    }
    if (password.length < 4) {
      return 'Kata sandi minimal 4 karakter.';
    }

    // Jika input mengandung 'driver' atau nomor telepon driver, otomatis arahkan ke role Driver
    if (cleanInput.contains('driver') || cleanInput == '081199887766') {
      _selectedAuthRole = AlmovaRole.driver;
    } else if (cleanInput.contains('customer') || cleanInput == '081288990011') {
      _selectedAuthRole = AlmovaRole.customer;
    }

    final matched = _accounts.where(
      (acc) =>
          (acc.email.toLowerCase() == cleanInput || acc.phone == cleanInput) &&
          acc.role == selectedAuthRole,
    );

    if (matched.isNotEmpty) {
      final account = matched.first;
      if (account.password != password) {
        return 'Kata sandi tidak sesuai. Gunakan "password123" untuk akun demo.';
      }
      _currentUser = account;
    } else {
      // Buat sesi baru secara ramah pengguna sesuai role yang dipilih
      final nameFromEmail = cleanInput.split('@').first;
      final formattedName = nameFromEmail.isNotEmpty
          ? '${nameFromEmail[0].toUpperCase()}${nameFromEmail.substring(1)}'
          : (selectedAuthRole.isDriver ? 'Mitra Driver' : 'Pelanggan ALMOVA');

      final newAccount = AlmovaUserAccount(
        id: 'USR-${DateTime.now().millisecondsSinceEpoch}',
        fullName: formattedName,
        email: cleanInput.contains('@') ? cleanInput : '$cleanInput@almova.id',
        phone: cleanInput.contains('@') ? '081299887766' : cleanInput,
        password: password,
        role: selectedAuthRole,
      );
      _accounts.add(newAccount);
      _currentUser = newAccount;
    }

    _selectedTabIndex = 0;
    _stage = AppNavigationStage.authenticatedDashboard;
    notifyListeners();
    return null;
  }

  /// Proses Pendaftaran (Register) akun baru Customer atau Driver.
  String? register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String vehiclePlate = 'B 2026 ALV',
  }) {
    final cleanName = fullName.trim();
    final cleanContact = email.trim().toLowerCase();
    final cleanPhone = phone.trim().isEmpty ? '081299887766' : phone.trim();

    if (cleanName.length < 2) {
      return 'Nama lengkap minimal 2 karakter.';
    }
    if (cleanContact.length < 4) {
      return 'Masukkan email atau nomor telepon yang valid.';
    }
    if (password.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }

    final resolvedEmail =
        cleanContact.contains('@') ? cleanContact : '$cleanContact@almova.id';
    final resolvedPhone =
        cleanContact.contains('@') ? cleanPhone : cleanContact;

    final newAccount = AlmovaUserAccount(
      id: 'USR-${DateTime.now().millisecondsSinceEpoch}',
      fullName: cleanName,
      email: resolvedEmail,
      phone: resolvedPhone,
      password: password,
      role: selectedAuthRole,
      vehiclePlate:
          vehiclePlate.trim().isEmpty ? 'B 2026 ALV' : vehiclePlate.trim(),
    );

    _accounts.removeWhere(
      (a) =>
          a.email.toLowerCase() == resolvedEmail && a.role == selectedAuthRole,
    );
    _accounts.add(newAccount);
    _currentUser = newAccount;
    _selectedTabIndex = 0;
    _stage = AppNavigationStage.authenticatedDashboard;
    notifyListeners();
    return null;
  }

  /// Keluar (Logout) kembali ke halaman Login / Daftar.
  String? logout() {
    if (_activeTrip != null) {
      return 'Selesaikan perjalanan aktif terlebih dahulu sebelum keluar akun.';
    }
    _currentUser = null;
    _selectedTabIndex = 0;
    _isRegisterMode = false;
    _stage = AppNavigationStage.authScreen;
    notifyListeners();
    return null;
  }

  // ===========================================================================
  // DASHBOARD & TRANSACTION ACTIONS
  // ===========================================================================

  void selectTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void selectService(String serviceId, {bool goToBooking = false}) {
    _selectedServiceId = serviceId;
    if (goToBooking) {
      _selectedTabIndex = 1;
    }
    notifyListeners();
  }

  void toggleRiderAccountType() {
    _riderAccountType = _riderAccountType == RiderAccountType.personal
        ? RiderAccountType.corporate
        : RiderAccountType.personal;
    notifyListeners();
  }

  void updatePickup(String value) {
    _pickup = value;
    notifyListeners();
  }

  void updateDestination(String value) {
    _destination = value;
    notifyListeners();
  }

  void swapLocations() {
    final temp = _pickup;
    _pickup = _destination;
    _destination = temp;
    notifyListeners();
  }

  void applyPromoCode(String code) {
    _activePromoCode = code;
    notifyListeners();
  }

  void setHistoryFilter(String filter) {
    _historyFilter = filter;
    notifyListeners();
  }

  void toggleDriverOnline() {
    _isDriverOnline = !_isDriverOnline;
    notifyListeners();
  }

  void rejectIncomingOrder() {
    _isIncomingOrderAvailable = false;
    notifyListeners();
  }

  void refreshIncomingOrder() {
    _isIncomingOrderAvailable = true;
    notifyListeners();
  }

  void markNotificationsRead() {
    _notificationsRead = true;
    notifyListeners();
  }

  static const MethodChannel _nativeChannel =
      MethodChannel('id.almova.mobile/native_device');

  void toggleTripAlerts(bool value) {
    _tripAlertsEnabled = value;
    notifyListeners();
  }

  /// Meminta Izin Lokasi GPS Sistem Android Asli (`ACCESS_FINE_LOCATION`),
  /// mengambil koordinat GPS nyata dari perangkat HP, dan mengubahnya menjadi
  /// nama jalan/alamat asli via OpenStreetMap Nominatim.
  Future<bool> requestRealDeviceLocationPermission() async {
    try {
      final result = await _nativeChannel.invokeMethod<dynamic>(
        'requestLocationAndGetCoords',
      );
      if (result is Map) {
        final granted = result['granted'] == true;
        if (!granted) {
          _locationPermissionGranted = false;
          notifyListeners();
          return false;
        }
        final lat = (result['lat'] as num?)?.toDouble() ?? -6.2246;
        final lng = (result['lng'] as num?)?.toDouble() ?? 106.8096;

        String resolvedAddress =
            'Lokasi GPS (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})';
        try {
          final uri = Uri.parse(
            'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1',
          );
          final response = await http.get(
            uri,
            headers: const {'User-Agent': 'AlmovaMobilityApp/1.0'},
          ).timeout(const Duration(milliseconds: 3500));
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body) as Map<String, dynamic>;
            final displayName = data['display_name']?.toString() ?? '';
            if (displayName.isNotEmpty) {
              resolvedAddress =
                  displayName.split(',').take(3).join(',').trim();
            }
          }
        } catch (_) {}

        setLocationPermission(true, customDetectedAddress: resolvedAddress);
        return true;
      }
    } catch (_) {
      // Fallback jika dijalankan pada environment yang belum me-load ulang MainActivity
      setLocationPermission(
        true,
        customDetectedAddress: 'Jl. Jend. Sudirman Kav. 52-53 (SCBD), Jakarta',
      );
      return true;
    }
    return false;
  }

  /// Meminta Izin Notifikasi Sistem Android Asli (`POST_NOTIFICATIONS` pada Android 13+)
  /// sekaligus memunculkan notifikasi sistem Android nyata di status bar HP.
  Future<bool> requestRealDeviceNotificationPermission({
    String title = 'ALMOVA — Notifikasi Aktif',
    String body =
        'Anda akan menerima update real-time posisi driver & status perjalanan.',
  }) async {
    try {
      final granted = await _nativeChannel.invokeMethod<bool>(
        'requestNotificationPermission',
        {'title': title, 'body': body},
      );
      final isGranted = granted ?? true;
      setNotificationPermission(isGranted);
      return isGranted;
    } catch (_) {
      setNotificationPermission(true);
      return true;
    }
  }

  /// Menampilkan notifikasi sistem Android nyata di bilah status HP (misal saat Driver ditemukan).
  Future<void> triggerRealSystemNotification({
    required String title,
    required String body,
  }) async {
    try {
      await _nativeChannel.invokeMethod<void>(
        'showSystemNotification',
        {'title': title, 'body': body},
      );
    } catch (_) {}
  }

  /// Mengatur status izin Lokasi GPS Saya (`ACCESS_FINE_LOCATION`).
  /// Jika diizinkan, otomatis memperbarui lokasi penjemputan ke posisi GPS terdeteksi.
  void setLocationPermission(bool granted, {String? customDetectedAddress}) {
    _locationPermissionGranted = granted;
    if (granted) {
      if (customDetectedAddress != null &&
          customDetectedAddress.trim().isNotEmpty) {
        _detectedCurrentAddress = customDetectedAddress.trim();
      }
      _pickup = detectedCurrentAddress;
    }
    notifyListeners();
  }

  /// Mengatur status izin Notifikasi (`POST_NOTIFICATIONS`).
  void setNotificationPermission(bool granted) {
    _notificationPermissionGranted = granted;
    _tripAlertsEnabled = granted;
    if (granted) {
      _notificationsRead = false;
    }
    notifyListeners();
  }

  void updateProfileName(String newName) {
    final trimmed = newName.trim();
    if (trimmed.length < 2 || _currentUser == null) return;
    _currentUser = _currentUser!.copyWith(fullName: trimmed);
    notifyListeners();
  }

  /// Konfirmasi pemesanan perjalanan oleh pelanggan.
  String? confirmCustomerBooking() {
    if (_activeTrip != null) {
      return 'Masih ada perjalanan aktif yang sedang berlangsung.';
    }
    if (_pickup.trim().isEmpty || _destination.trim().isEmpty) {
      return 'Mohon lengkapi lokasi penjemputan dan tujuan perjalanan.';
    }
    final price = totalEstimatedPrice;
    final payMethod = selectedPaymentMethod;

    // Jika memilih ALMOVA Pay, validasi & potong saldo dompet digital
    if (payMethod == AlmovaPaymentMethod.almovaPay) {
      if (_customerBalance < price) {
        return 'Saldo ALMOVA Pay belum mencukupi. Silakan Top Up atau pilih QRIS / Tunai.';
      }
      _customerBalance -= price;
      _customerTransactions.insert(
        0,
        WalletTransaction(
          label: 'Perjalanan ${selectedService.name} (ALMOVA Pay)',
          amount: -price,
          timeLabel: 'Baru saja',
        ),
      );
    } else {
      // Catat riwayat pembayaran QRIS / Tunai pada mutasi transaksi
      _customerTransactions.insert(
        0,
        WalletTransaction(
          label: 'Perjalanan ${selectedService.name} (${payMethod.label})',
          amount: -price,
          timeLabel: 'Baru saja',
        ),
      );
    }

    final svc = selectedService;
    final assignedDriverName = svc.isPremium
        ? 'Hendra Wijaya'
        : svc.isElectric
            ? 'Rizky Pratama'
            : 'Budi Santoso';
    final assignedPlate = svc.isPremium
        ? 'B 1829 ALV'
        : svc.isElectric
            ? 'B 2045 EVX'
            : 'B 1492 ALM';
    final assignedVehicle = svc.isPremium
        ? 'Toyota Alphard Executive · Hitam Metalik'
        : svc.isElectric
            ? 'Hyundai IONIQ 5 Signature · Midnight Black'
            : 'Toyota Raize GR Sport · Obsidian Black';

    // Jalankan pemanggilan background ke real API
    _repository.createBookingApi(
      pickupAddress: _pickup,
      destinationAddress: _destination,
      serviceName: svc.name,
      paymentMethod: payMethod.label,
      price: price,
      pickupLat: -6.2246,
      pickupLng: 106.8096,
      destinationLat: -6.2254,
      destinationLng: 106.8012,
    );

    final randomSuffix =
        DateTime.now().millisecondsSinceEpoch.toString().substring(9);
    _activeTrip = AlmovaTrip(
      id: 'ALV-$randomSuffix',
      dateLabel: 'Baru saja',
      pickup: _pickup.trim(),
      destination: _destination.trim(),
      serviceName: svc.name,
      fleetType: svc.isPremium ? 'Armada Eksekutif' : 'Armada Mitra',
      price: price,
      status: 'Aktif',
      rating: '5.0',
      driverName: assignedDriverName,
      vehiclePlate: assignedPlate,
      vehicleModel: assignedVehicle,
      paymentMethod: payMethod.label,
      initiatedByRole: AlmovaRole.customer,
    );

    _selectedTabIndex = 0;
    notifyListeners();
    triggerRealSystemNotification(
      title: 'Driver ALMOVA Ditemukan! ($assignedDriverName · $assignedPlate)',
      body: 'Armada ${svc.name} sedang menuju titik jemput: ${_pickup.trim()}',
    );
    return null;
  }

  /// Penerimaan order masuk oleh mitra pengemudi.
  String? acceptDriverOrder() {
    if (_activeTrip != null) {
      return 'Masih ada perjalanan aktif.';
    }

    final randomSuffix =
        DateTime.now().millisecondsSinceEpoch.toString().substring(10);
    _activeTrip = AlmovaTrip(
      id: 'ALV-M$randomSuffix',
      dateLabel: 'Baru saja',
      pickup: 'Menara Sudirman, SCBD Jakarta',
      destination: 'Pacific Place Mall, Senayan',
      serviceName: 'ALMOVA Premium',
      fleetType: 'Armada Mitra',
      price: 125000,
      status: 'Aktif',
      rating: '5.0',
      driverName: currentProfileName,
      vehiclePlate: currentVehiclePlate,
      vehicleModel: 'Toyota Camry Executive · Hitam Metalik',
      paymentMethod: 'ALMOVA Pay',
      initiatedByRole: AlmovaRole.driver,
    );
    _isIncomingOrderAvailable = false;
    notifyListeners();
    return null;
  }

  /// Menyelesaikan perjalanan aktif dan mencatatnya ke dalam riwayat.
  void completeActiveTrip() {
    final current = _activeTrip;
    if (current == null) return;

    final completed = AlmovaTrip(
      id: current.id,
      dateLabel: 'Baru saja',
      pickup: current.pickup,
      destination: current.destination,
      serviceName: current.serviceName,
      fleetType: current.fleetType,
      price: current.price,
      status: 'Selesai',
      rating: '5.0',
      driverName: current.driverName,
      vehiclePlate: current.vehiclePlate,
      vehicleModel: current.vehicleModel,
      paymentMethod: current.paymentMethod,
      initiatedByRole: current.initiatedByRole,
    );

    _tripHistory.insert(0, completed);

    if (current.initiatedByRole == AlmovaRole.driver) {
      final netDriverShare = (current.price * 0.80).round();
      _driverBalance += netDriverShare;
      _driverTransactions.insert(
        0,
        WalletTransaction(
          label: 'Pendapatan Bersih ${current.id}',
          amount: netDriverShare,
          timeLabel: 'Baru saja',
        ),
      );
    }

    _activeTrip = null;
    _selectedTabIndex = 2; // Arahkan ke tab Riwayat
    notifyListeners();
  }

  /// Top Up saldo pelanggan atau Tarik Dana mitra pengemudi.
  String? processWalletMutation({required int amount, required bool isTopUp}) {
    if (amount < 10000 || amount > 25000000) {
      return 'Masukkan nominal antara Rp 10.000 hingga Rp 25.000.000.';
    }

    if (currentRole.isDriver) {
      if (!isTopUp && amount > _driverBalance) {
        return 'Saldo Dompet Mitra tidak mencukupi.';
      }
      final delta = isTopUp ? amount : -amount;
      _driverBalance += delta;
      _driverTransactions.insert(
        0,
        WalletTransaction(
          label: isTopUp ? 'Top Up Dompet Mitra' : 'Penarikan Dana ke Rekening',
          amount: delta,
          timeLabel: 'Baru saja',
        ),
      );
    } else {
      if (!isTopUp && amount > _customerBalance) {
        return 'Saldo ALMOVA Pay tidak mencukupi.';
      }
      final delta = isTopUp ? amount : -amount;
      _customerBalance += delta;
      _customerTransactions.insert(
        0,
        WalletTransaction(
          label: isTopUp ? 'Top Up ALMOVA Pay' : 'Penarikan Saldo ALMOVA Pay',
          amount: delta,
          timeLabel: 'Baru saja',
        ),
      );
    }

    notifyListeners();
    return null;
  }
}
