import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../../../../domain/models/almova_models.dart';
import '../../../core/theme/almova_theme.dart';
import '../../../core/widgets/almova_logo.dart';
import '../../../core/widgets/jakarta_map_card.dart';

/// Tahapan Real-Time Perjalanan Aktif:
/// 1. `driverToPickup`: Armada bergerak dari lokasi awal driver menuju titik penjemputan.
/// 2. `arrivedAtPickup`: Armada tiba di titik penjemputan penumpang.
/// 3. `headingToDestination`: Perjalanan dari titik penjemputan menuju lokasi tujuan.
enum LiveTripPhase {
  driverToPickup,
  arrivedAtPickup,
  headingToDestination,
}

/// Halaman Full-Page Monitoring Perjalanan Aktif (Real Map dengan `flutter_map` & OSRM).
///
/// Fitur Utama:
/// - Peta OpenStreetMap real-time gratis (tanpa API key berbayar).
/// - Menghitung rute jalan raya asli & estimasi jarak (km) + waktu tiba (menit/detik)
///   secara real dari **Lokasi Awal Driver -> Lokasi Penjemputan -> Lokasi Tujuan**.
/// - Animasi pergerakan mobil driver secara mulus di sepanjang koordinat jalan raya Jakarta.
/// - Kontrol interaktif untuk memusatkan kamera peta, mempercepat simulasi,
///   atau menyelesaikan perjalanan.
class ActiveTripLiveMapPage extends StatefulWidget {
  const ActiveTripLiveMapPage({
    super.key,
    required this.trip,
    required this.isDriverView,
    required this.onCompleteTrip,
  });

  final AlmovaTrip trip;
  final bool isDriverView;
  final VoidCallback onCompleteTrip;

  @override
  State<ActiveTripLiveMapPage> createState() => _ActiveTripLiveMapPageState();
}

class _ActiveTripLiveMapPageState extends State<ActiveTripLiveMapPage> {
  final MapController _mapController = MapController();
  static const Distance _geoDistance = Distance();

  late final LatLng _driverStartCoord;
  late final LatLng _pickupCoord;
  late final LatLng _destinationCoord;

  // Waypoint rute jalan raya
  List<LatLng> _routeDriverToPickup = [];
  List<LatLng> _routePickupToDest = [];

  // Posisi real-time mobil driver & progres
  late LatLng _currentDriverCoord;
  double _driverBearingRadians = 0.0;
  LiveTripPhase _phase = LiveTripPhase.driverToPickup;
  double _phaseProgress = 0.0; // 0.0 -> 1.0

  // Metrik jarak & waktu real-time
  double _totalPhaseDistanceKm = 1.4;
  double _remainingDistanceKm = 1.4;
  int _remainingEtaMinutes = 4;
  int _remainingEtaSeconds = 20;
  bool _followDriver = true;
  final bool _isPaused = false;
  int _arrivedHoldTicks = 0;
  bool _hasTriggeredAutoComplete = false;

  Timer? _movementTimer;

  @override
  void initState() {
    super.initState();
    _pickupCoord = _resolveJakartaCoordinate(
      widget.trip.pickup,
      fallback: const LatLng(-6.2246, 106.8096), // Menara Sudirman / SCBD
    );
    var resolvedDest = _resolveJakartaCoordinate(
      widget.trip.destination,
      fallback: const LatLng(-6.1931, 106.8220), // Bundaran HI / Thamrin
      isDestination: true,
    );
    if ((_pickupCoord.latitude - resolvedDest.latitude).abs() < 0.001 &&
        (_pickupCoord.longitude - resolvedDest.longitude).abs() < 0.001) {
      resolvedDest = LatLng(
        _pickupCoord.latitude + 0.0185,
        _pickupCoord.longitude + 0.0110,
      );
    }
    _destinationCoord = resolvedDest;

    // Posisi awal driver sekitar 1.1 - 1.6 km dari titik penjemputan (mis. Senopati / Semanggi)
    _driverStartCoord = LatLng(
      _pickupCoord.latitude - 0.0088,
      _pickupCoord.longitude - 0.0065,
    );
    _currentDriverCoord = _driverStartCoord;

    // Inisialisasi rute jalan raya default Jakarta (instant) lalu perkaya dengan OSRM API
    _routeDriverToPickup = _buildRealisticJakartaRoadCurve(
      _driverStartCoord,
      _pickupCoord,
      viaOffsetLat: -0.0025,
      viaOffsetLng: 0.0032,
    );
    _routePickupToDest = _buildRealisticJakartaRoadCurve(
      _pickupCoord,
      _destinationCoord,
      viaOffsetLat: 0.0035,
      viaOffsetLng: -0.0028,
    );

    _recalculateLiveTelemetry();
    _fetchOsrmRealRoadRoutes();
    _startRealTimeSimulation();
  }

  @override
  void dispose() {
    _movementTimer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  /// Resolusi nama lokasi populer Jakarta menjadi koordinat GPS nyata (`LatLng`).
  LatLng _resolveJakartaCoordinate(
    String placeName, {
    required LatLng fallback,
    bool isDestination = false,
  }) {
    final lower = placeName.toLowerCase();
    if (lower.contains('sudirman') || lower.contains('scbd')) {
      return const LatLng(-6.2228, 106.8088); // Menara Sudirman / SCBD
    }
    if (lower.contains('pacific place') || lower.contains('senayan')) {
      return const LatLng(-6.2243, 106.8098) == fallback && isDestination
          ? const LatLng(-6.2275, 106.7988) // Plaza Senayan / Senayan City
          : const LatLng(-6.2254, 106.8012); // Kawasan Senayan / Pacific Place
    }
    if (lower.contains('plaza indonesia') ||
        lower.contains('thamrin') ||
        lower.contains('hyatt')) {
      return const LatLng(-6.1931, 106.8220); // Bundaran HI / Thamrin
    }
    if (lower.contains('gambir') || lower.contains('monas')) {
      return const LatLng(-6.1767, 106.8306); // Stasiun Gambir
    }
    if (lower.contains('halim') || lower.contains('bandara')) {
      return const LatLng(-6.2666, 106.8913); // Bandara Halim
    }
    if (lower.contains('kuningan') || lower.contains('mega kuningan')) {
      return const LatLng(-6.2297, 106.8266); // Mega Kuningan
    }
    if (lower.contains('kemang')) {
      return const LatLng(-6.2607, 106.8133); // Kemang Village
    }
    if (lower.contains('senopati')) {
      return const LatLng(-6.2329, 106.8077); // Senopati
    }
    return isDestination
        ? const LatLng(-6.2088, 106.8222) // Dukuh Atas / Sudirman Tengah
        : fallback;
  }

  /// Membuat poligon jalan raya realistis jika offline atau sembari menunggu OSRM.
  List<LatLng> _buildRealisticJakartaRoadCurve(
    LatLng start,
    LatLng end, {
    required double viaOffsetLat,
    required double viaOffsetLng,
  }) {
    final mid1 = LatLng(
      start.latitude + (end.latitude - start.latitude) * 0.35 + viaOffsetLat,
      start.longitude +
          (end.longitude - start.longitude) * 0.30 +
          viaOffsetLng * 0.5,
    );
    final mid2 = LatLng(
      start.latitude +
          (end.latitude - start.latitude) * 0.72 -
          viaOffsetLat * 0.4,
      start.longitude + (end.longitude - start.longitude) * 0.75 + viaOffsetLng,
    );

    final controlPoints = [start, mid1, mid2, end];
    final densePoints = <LatLng>[];
    const segmentsPerLeg = 28;

    for (int i = 0; i < controlPoints.length - 1; i++) {
      final p0 = controlPoints[i];
      final p1 = controlPoints[i + 1];
      for (int s = 0; s < segmentsPerLeg; s++) {
        final t = s / segmentsPerLeg;
        densePoints.add(
          LatLng(
            p0.latitude + (p1.latitude - p0.latitude) * t,
            p0.longitude + (p1.longitude - p0.longitude) * t,
          ),
        );
      }
    }
    densePoints.add(end);
    return densePoints;
  }

  /// Mengambil geometri jalan raya asli Jakarta dari server OSRM gratis.
  Future<void> _fetchOsrmRealRoadRoutes() async {
    try {
      final leg1 = await _queryOsrmRoute(_driverStartCoord, _pickupCoord);
      final leg2 = await _queryOsrmRoute(_pickupCoord, _destinationCoord);
      if (!mounted) return;
      setState(() {
        if (leg1.length > 2) _routeDriverToPickup = leg1;
        if (leg2.length > 2) _routePickupToDest = leg2;
        _recalculateLiveTelemetry();
      });
    } catch (_) {
      // Tetap gunakan rute jalan raya lokal apabila jaringan dibatasi sandbox
    }
  }

  Future<List<LatLng>> _queryOsrmRoute(LatLng from, LatLng to) async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${from.longitude},${from.latitude};${to.longitude},${to.latitude}'
      '?overview=full&geometries=geojson',
    );
    final response =
        await http.get(url).timeout(const Duration(milliseconds: 3500));
    if (response.statusCode != 200) return const [];

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final routes = decoded['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) return const [];

    final geometry =
        (routes.first as Map<String, dynamic>)['geometry'] as Map<String, dynamic>;
    final coords = geometry['coordinates'] as List<dynamic>;

    return coords.map((c) {
      final pair = c as List<dynamic>;
      return LatLng(
        (pair[1] as num).toDouble(),
        (pair[0] as num).toDouble(),
      );
    }).toList();
  }

  /// Menghitung panjang rute aktual dalam kilometer dari daftar koordinat.
  double _calculatePolylineDistanceKm(List<LatLng> pts) {
    if (pts.length < 2) return 0.5;
    double meters = 0;
    for (int i = 0; i < pts.length - 1; i++) {
      meters += _geoDistance.as(LengthUnit.Meter, pts[i], pts[i + 1]);
    }
    return meters / 1000.0;
  }

  /// Menginterpolasi posisi dan arah hadap (bearing) mobil pada polyline rute aktif.
  void _recalculateLiveTelemetry() {
    final activeRoute = _phase == LiveTripPhase.driverToPickup
        ? _routeDriverToPickup
        : _routePickupToDest;

    if (activeRoute.isEmpty) return;

    _totalPhaseDistanceKm = _calculatePolylineDistanceKm(activeRoute);
    final clampedProgress = _phaseProgress.clamp(0.0, 1.0);

    final exactIndex = clampedProgress * (activeRoute.length - 1);
    final lowerIdx = exactIndex.floor().clamp(0, activeRoute.length - 1);
    final upperIdx = exactIndex.ceil().clamp(0, activeRoute.length - 1);
    final localT = exactIndex - lowerIdx;

    final pA = activeRoute[lowerIdx];
    final pB = activeRoute[upperIdx];

    _currentDriverCoord = LatLng(
      pA.latitude + (pB.latitude - pA.latitude) * localT,
      pA.longitude + (pB.longitude - pA.longitude) * localT,
    );

    if (lowerIdx < activeRoute.length - 1) {
      final nextPt = activeRoute[lowerIdx + 1];
      final dLat = nextPt.latitude - pA.latitude;
      final dLon = nextPt.longitude - pA.longitude;
      if (dLat.abs() > 1e-7 || dLon.abs() > 1e-7) {
        _driverBearingRadians = math.atan2(dLon, dLat);
      }
    }

    // Hitung sisa jarak riil dari posisi mobil saat ini ke target fase
    _remainingDistanceKm =
        (_totalPhaseDistanceKm * (1.0 - clampedProgress)).clamp(0.0, 99.0);

    // Kecepatan rata-rata lalu lintas Jakarta ~ 26 km/jam (sekitar 2.3 menit per km)
    final totalRemainingSeconds =
        (_remainingDistanceKm * 138).round().clamp(0, 7200);
    _remainingEtaMinutes = totalRemainingSeconds ~/ 60;
    _remainingEtaSeconds = totalRemainingSeconds % 60;
  }

  void _startRealTimeSimulation() {
    _movementTimer?.cancel();
    _movementTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted || _isPaused) return;

      setState(() {
        if (_phase == LiveTripPhase.driverToPickup) {
          _phaseProgress += 0.0085;
          if (_phaseProgress >= 1.0) {
            _phaseProgress = 1.0;
            _phase = LiveTripPhase.arrivedAtPickup;
            _arrivedHoldTicks = 0;
          }
        } else if (_phase == LiveTripPhase.arrivedAtPickup) {
          // Pada tampilan Customer, otomatis lanjut jalan setelah driver tiba di titik jemput (~2.5 detik)
          if (!widget.isDriverView) {
            _arrivedHoldTicks++;
            if (_arrivedHoldTicks >= 10) {
              _phase = LiveTripPhase.headingToDestination;
              _phaseProgress = 0.0;
            }
          }
        } else if (_phase == LiveTripPhase.headingToDestination) {
          _phaseProgress += 0.0070;
          if (_phaseProgress >= 1.0) {
            _phaseProgress = 1.0;
            if (!widget.isDriverView && !_hasTriggeredAutoComplete) {
              _hasTriggeredAutoComplete = true;
              _movementTimer?.cancel();
              Future.delayed(const Duration(milliseconds: 600), () {
                if (!mounted) return;
                Navigator.of(context).pop();
                widget.onCompleteTrip();
              });
            }
          }
        }
        _recalculateLiveTelemetry();
      });

      if (_followDriver && mounted) {
        try {
          _mapController.move(
            _currentDriverCoord,
            _mapController.camera.zoom,
          );
        } catch (_) {
          // Abaikan jika MapController belum siap pada frame pertama
        }
      }
    });
  }

  void _advanceToNextPhaseOrComplete() {
    if (_phase == LiveTripPhase.driverToPickup) {
      setState(() {
        _phase = LiveTripPhase.arrivedAtPickup;
        _phaseProgress = 1.0;
        _recalculateLiveTelemetry();
      });
    } else if (_phase == LiveTripPhase.arrivedAtPickup) {
      setState(() {
        _phase = LiveTripPhase.headingToDestination;
        _phaseProgress = 0.0;
        _recalculateLiveTelemetry();
      });
    } else {
      Navigator.of(context).pop();
      widget.onCompleteTrip();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeRoute = _phase == LiveTripPhase.headingToDestination
        ? _routePickupToDest
        : _routeDriverToPickup;

    // Potong rute yang masih harus ditempuh di depan mobil agar visual lebih jelas
    final splitIndex =
        (_phaseProgress * (activeRoute.length - 1)).floor().clamp(
              0,
              activeRoute.length - 1,
            );
    final completedSegment = activeRoute.sublist(0, splitIndex + 1);
    final upcomingSegment = [
      _currentDriverCoord,
      ...activeRoute.sublist(splitIndex),
    ];

    return Scaffold(
      backgroundColor: AlmovaColors.obsidianBlack,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Stack(
            children: [
              // ===============================================================
              // 1. REAL INTERACTIVE OPENSTREETMAP (flutter_map + CARTO Dark Matter)
              // ===============================================================
              const Positioned.fill(
                child: AlmovaLuxuryMapBackground(),
              ),
              Positioned.fill(
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _currentDriverCoord,
                    initialZoom: 15.2,
                    minZoom: 11.0,
                    maxZoom: 18.5,
                    backgroundColor: Colors.transparent,
                    onPositionChanged: (_, hasGesture) {
                      if (hasGesture && _followDriver) {
                        setState(() => _followDriver = false);
                      }
                    },
                  ),
                  children: [
                    // Layer Peta OpenStreetMap Gratis Dark-Navy Luxury (Tanpa API Key)
                    const AlmovaFreeDarkTileLayer(),

                    // Polyline Rute Sekunder (Rute menuju tujuan akhir saat masih menjemput)
                    if (_phase != LiveTripPhase.headingToDestination)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _routePickupToDest,
                            strokeWidth: 3.5,
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ],
                      ),

                    // Polyline Rute yang Sudah Dilewati Driver
                    if (completedSegment.length >= 2)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: completedSegment,
                            strokeWidth: 4.0,
                            color: AlmovaColors.slateMuted.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ],
                      ),

                    // Polyline Rute Aktif di Depan Mobil (Champagne Gold Menyala)
                    if (upcomingSegment.length >= 2)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: upcomingSegment,
                            strokeWidth: 5.5,
                            color: AlmovaColors.champagneGold,
                            borderStrokeWidth: 2.0,
                            borderColor: AlmovaColors.obsidianBlack,
                          ),
                        ],
                      ),

                    // Marker Lokasi Awal Driver, Titik Penjemputan, Tujuan, & Mobil Bergerak
                    MarkerLayer(
                      markers: [
                        // 1. Marker Lokasi Awal Driver
                        Marker(
                          point: _driverStartCoord,
                          width: 90,
                          height: 44,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AlmovaColors.obsidianBlack.withValues(
                                    alpha: 0.85,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: const Text(
                                  'Awal Driver',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: Colors.white54,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AlmovaColors.obsidianBlack,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 2. Marker Lokasi Penjemputan (Pickup Pin)
                        Marker(
                          point: _pickupCoord,
                          width: 120,
                          height: 58,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AlmovaColors.skyInfo,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.4),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  'Titik Jemput',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: AlmovaColors.obsidianBlack,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: AlmovaColors.skyInfo,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.person_pin_circle_rounded,
                                  size: 13,
                                  color: AlmovaColors.obsidianBlack,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 3. Marker Lokasi Tujuan (Destination Gold Pin)
                        Marker(
                          point: _destinationCoord,
                          width: 120,
                          height: 58,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AlmovaColors.champagneGold,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.4),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  'Tujuan',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: AlmovaColors.obsidianBlack,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: AlmovaColors.champagneGold,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AlmovaColors.obsidianBlack,
                                    width: 3,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.flag_rounded,
                                  size: 12,
                                  color: AlmovaColors.obsidianBlack,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 4. Marker Armada Mobil ALMOVA Bergerak Real-Time
                        Marker(
                          point: _currentDriverCoord,
                          width: 64,
                          height: 64,
                          child: _LiveCarMarker(
                            bearingRadians: _driverBearingRadians,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // 2. HEADER FLOATING: TOMBOL KEMBALI & TELEMETRI REAL-TIME
              // ===============================================================
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Tombol Kembali
                          InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AlmovaColors.midnightNavy.withValues(
                                  alpha: 0.92,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AlmovaColors.champagneGold.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Banner Status & Estimasi Real-time
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AlmovaColors.midnightNavy.withValues(
                                  alpha: 0.94,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AlmovaColors.champagneGold.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.35),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const AlmovaBrandLogo(size: 30),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _phaseHeaderTitle(),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _phaseSubtitleTelemetry(),
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: AlmovaColors.champagneGold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Tombol Kontrol Kamera Peta (Ikuti Mobil / Lihat Seluruh Rute)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _MapControlPill(
                            icon: _followDriver
                                ? Icons.gps_fixed_rounded
                                : Icons.gps_not_fixed_rounded,
                            label: _followDriver
                                ? 'Mengikuti Driver'
                                : 'Pusatkan Driver',
                            active: _followDriver,
                            onTap: () {
                              setState(() => _followDriver = true);
                              _mapController.move(_currentDriverCoord, 15.6);
                            },
                          ),
                          const SizedBox(width: 8),
                          _MapControlPill(
                            icon: Icons.zoom_out_map_rounded,
                            label: 'Fokus Jemput',
                            active: false,
                            onTap: () {
                              setState(() => _followDriver = false);
                              _mapController.move(_pickupCoord, 15.0);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ===============================================================
              // 3. PANEL BAWAH: INFO DRIVER/KENDARAAN, TIMELINE & AKSI
              // ===============================================================
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  decoration: BoxDecoration(
                    color: AlmovaColors.midnightNavy.withValues(alpha: 0.97),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    border: Border(
                      top: BorderSide(
                        color:
                            AlmovaColors.champagneGold.withValues(alpha: 0.45),
                        width: 1.4,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.55),
                        blurRadius: 28,
                        offset: const Offset(0, -8),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Baris Metrik Real-Time (Sisa Jarak, Waktu Tiba, Tarif)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AlmovaColors.navySurface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _LiveMetricColumn(
                                label: _phase ==
                                        LiveTripPhase.headingToDestination
                                    ? 'JARAK KE TUJUAN'
                                    : 'JARAK KE JEMPUT',
                                value:
                                    '${_remainingDistanceKm.toStringAsFixed(2)} km',
                                valueColor: Colors.white,
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: Colors.white12,
                              ),
                              _LiveMetricColumn(
                                label: 'ESTIMASI TIBA (REAL)',
                                value: _phase == LiveTripPhase.arrivedAtPickup
                                    ? 'Tiba di Titik'
                                    : '${_remainingEtaMinutes}m ${_remainingEtaSeconds}d',
                                valueColor: AlmovaColors.champagneGold,
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: Colors.white12,
                              ),
                              _LiveMetricColumn(
                                label: 'TARIF LAYANAN',
                                value: AlmovaFormatters.idr(widget.trip.price),
                                valueColor: AlmovaColors.emeraldSuccess,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Info Pengemudi & Kendaraan
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: AlmovaColors.goldGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.directions_car_filled_rounded,
                                color: AlmovaColors.obsidianBlack,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        widget.trip.driverName,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AlmovaColors.champagneGold
                                              .withValues(alpha: 0.18),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          widget.trip.vehiclePlate,
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: AlmovaColors.champagneGold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${widget.trip.serviceName} · ${widget.trip.paymentMethod} · ★ 4.98',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AlmovaColors.slateLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Rute Penjemputan -> Tujuan
                        Theme(
                          data: AlmovaTheme.darkTheme(),
                          child: RouteTimelineView(
                            pickup: widget.trip.pickup,
                            destination: widget.trip.destination,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Bagian Bawah:
                        // - Jika Driver (`widget.isDriverView == true`): Tampilkan tombol aksi operasional Driver.
                        // - Jika Customer (`widget.isDriverView == false`): Tampilkan indikator pemantauan pasif (Customer hanya memantau posisi driver).
                        if (widget.isDriverView)
                          Row(
                            children: [
                              if (_phase !=
                                  LiveTripPhase.headingToDestination) ...[
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: _advanceToNextPhaseOrComplete,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                          AlmovaColors.champagneGold,
                                      side: const BorderSide(
                                        color: AlmovaColors.champagneGold,
                                      ),
                                      minimumSize: const Size.fromHeight(48),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: Text(
                                      _phase == LiveTripPhase.driverToPickup
                                          ? 'Tiba di Jemput'
                                          : 'Mulai Jalan →',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                              Expanded(
                                flex: 2,
                                child: AlmovaGoldButton(
                                  label: _phase == LiveTripPhase.arrivedAtPickup
                                      ? 'Penumpang Naik & Jalan'
                                      : 'Selesaikan Perjalanan',
                                  icon: Icons.check_circle_rounded,
                                  onPressed: () {
                                    if (_phase ==
                                        LiveTripPhase.arrivedAtPickup) {
                                      _advanceToNextPhaseOrComplete();
                                    } else {
                                      Navigator.of(context).pop();
                                      widget.onCompleteTrip();
                                    }
                                  },
                                ),
                              ),
                            ],
                          )
                        else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AlmovaColors.navySurface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AlmovaColors.champagneGold.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: AlmovaColors.emeraldSuccess,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _phase == LiveTripPhase.driverToPickup
                                        ? 'Memantau posisi driver menuju titik penjemputan Anda secara real-time...'
                                        : _phase ==
                                                LiveTripPhase.arrivedAtPickup
                                            ? 'Driver telah tiba di titik jemput. Silakan naik ke armada.'
                                            : 'Memantau perjalanan Anda menuju lokasi tujuan...',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _phaseHeaderTitle() {
    switch (_phase) {
      case LiveTripPhase.driverToPickup:
        return 'Driver Menuju Lokasi Penjemputan';
      case LiveTripPhase.arrivedAtPickup:
        return 'Driver Telah Tiba di Titik Jemput!';
      case LiveTripPhase.headingToDestination:
        return 'Dalam Perjalanan Menuju Tujuan';
    }
  }

  String _phaseSubtitleTelemetry() {
    switch (_phase) {
      case LiveTripPhase.driverToPickup:
        return 'Estimasi $_remainingEtaMinutes mnt $_remainingEtaSeconds dtk · ${_remainingDistanceKm.toStringAsFixed(2)} km dari titik jemput';
      case LiveTripPhase.arrivedAtPickup:
        return 'Armada B 1829 ALV siap di titik penjemputan Anda';
      case LiveTripPhase.headingToDestination:
        return 'Estimasi tiba $_remainingEtaMinutes mnt $_remainingEtaSeconds dtk · Sisa ${_remainingDistanceKm.toStringAsFixed(2)} km';
    }
  }
}

class _LiveCarMarker extends StatelessWidget {
  const _LiveCarMarker({required this.bearingRadians});

  final double bearingRadians;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Lingkaran radar berdenyut di sekitar mobil
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AlmovaColors.champagneGold.withValues(alpha: 0.22),
            border: Border.all(
              color: AlmovaColors.champagneGold.withValues(alpha: 0.45),
              width: 1.2,
            ),
          ),
        ),
        Transform.rotate(
          angle: bearingRadians,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AlmovaColors.obsidianBlack,
              shape: BoxShape.circle,
              border: Border.all(
                color: AlmovaColors.champagneGold,
                width: 2.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.navigation_rounded,
              size: 18,
              color: AlmovaColors.champagneGold,
            ),
          ),
        ),
      ],
    );
  }
}

class _MapControlPill extends StatelessWidget {
  const _MapControlPill({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AlmovaColors.midnightNavy.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? AlmovaColors.champagneGold
                : Colors.white.withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? AlmovaColors.champagneGold : Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: active ? AlmovaColors.champagneGold : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveMetricColumn extends StatelessWidget {
  const _LiveMetricColumn({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: AlmovaColors.slateLight,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w900,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
