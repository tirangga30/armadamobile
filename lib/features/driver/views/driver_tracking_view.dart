import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:provider/provider.dart';
import '../../../core/config/theme.dart';
import '../../../core/services/osrm_routing_service.dart';
import '../../../core/widgets/armada_osm_map.dart';
import '../../../core/widgets/armada_sidebar_nav.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../data/repositories/armada_api_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/driver_tracking_provider.dart';

class DriverTrackingView extends StatefulWidget {
  const DriverTrackingView({super.key});

  @override
  State<DriverTrackingView> createState() => _DriverTrackingViewState();
}

class _DriverTrackingViewState extends State<DriverTrackingView> {
  List<LatLng>? _roadPolylinePoints;
  String? _loadedDeliveryId;
  LatLng? _lastRoutedDriverPos;
  bool _isFetchingRoute = false;
  DriverTrackingProvider? _trackingProvider;

  @override
  void initState() {
    super.initState();
    _trackingProvider = context.read<DriverTrackingProvider>();
    _trackingProvider?.addListener(_onTrackingChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = context.read<AuthProvider>().user;
      final tracking = context.read<DriverTrackingProvider>();
      if (tracking.assignedDeliveries.isEmpty) {
        tracking.loadDriverDeliveries(driverId: user?.effectiveDriverId);
      } else {
        final activeId = _resolveActiveDeliveryId(tracking);
        if (activeId != null) {
          _fetchRoadPolyline(activeId);
        }
      }
    });
  }

  @override
  void dispose() {
    _trackingProvider?.removeListener(_onTrackingChanged);
    super.dispose();
  }

  String? _resolveActiveDeliveryId(DriverTrackingProvider tracking) {
    if (tracking.assignedDeliveries.isEmpty) return null;
    final active = tracking.assignedDeliveries.firstWhere(
      (d) => d.status == 'EN_ROUTE' || d.status == 'ACCEPTED' || d.status == 'ASSIGNED',
      orElse: () => tracking.assignedDeliveries.first,
    );
    return active.id;
  }

  LatLng _getNormalizedDriverPos(DriverTrackingProvider tracking) {
    final pos = tracking.currentPosition;
    final lat = pos?.latitude ?? -6.2088;
    final lng = pos?.longitude ?? 106.8456;
    final isOutsideIndonesia = lat > 10 || lat < -15 || lng < 95 || lng > 145;
    return isOutsideIndonesia ? const LatLng(-6.1980, 106.8450) : LatLng(lat, lng);
  }

  void _onTrackingChanged() {
    if (!mounted) return;
    final tracking = context.read<DriverTrackingProvider>();
    final activeId = _resolveActiveDeliveryId(tracking);
    if (activeId == null) return;

    final driverPos = _getNormalizedDriverPos(tracking);
    final movedEnough = _lastRoutedDriverPos == null ||
        (driverPos.latitude - _lastRoutedDriverPos!.latitude).abs() > 0.002 ||
        (driverPos.longitude - _lastRoutedDriverPos!.longitude).abs() > 0.002;

    if (activeId != _loadedDeliveryId || movedEnough) {
      _fetchRoadPolyline(activeId);
    }
  }

  Future<void> _fetchRoadPolyline(String deliveryId) async {
    if (_isFetchingRoute) return;
    _isFetchingRoute = true;
    _loadedDeliveryId = deliveryId;

    final tracking = context.read<DriverTrackingProvider>();
    final driverPos = _getNormalizedDriverPos(tracking);
    _lastRoutedDriverPos = driverPos;

    try {
      final activeDelivery = tracking.assignedDeliveries.firstWhere(
        (d) => d.id == deliveryId,
        orElse: () => tracking.assignedDeliveries.first,
      );

      final orderedStops = List.of(activeDelivery.stops)
        ..sort((a, b) => a.sequence.compareTo(b.sequence));

      final waypoints = <LatLng>[driverPos];
      for (final s in orderedStops) {
        if (s.latitude != null && s.longitude != null) {
          waypoints.add(LatLng(s.latitude!, s.longitude!));
        }
      }

      if (waypoints.length >= 2) {
        // Fetch street-by-street road geometry from OSRM
        final osrmPoints = await OsrmRoutingService.fetchRoadRoute(waypoints);
        if (!mounted) return;
        if (osrmPoints != null && osrmPoints.length >= 2) {
          setState(() {
            _roadPolylinePoints = osrmPoints;
          });
          return;
        }
      }

      // Secondary fallback: backend stored route geometry if OSRM unavailable
      ArmadaApiService api;
      try {
        api = context.read<ArmadaApiService>();
      } catch (_) {
        api = ArmadaApiService(client: DioClient(storageService: SecureStorageService()));
      }
      final routeGeo = await api.getCurrentDeliveryRoute(deliveryId);
      if (!mounted) return;
      if (routeGeo != null && routeGeo.polylinePoints.isNotEmpty) {
        setState(() {
          _roadPolylinePoints = routeGeo.polylinePoints;
        });
      }
    } catch (_) {
    } finally {
      _isFetchingRoute = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tracking = context.watch<DriverTrackingProvider>();
    final pos = tracking.currentPosition;

    // Default to central logistics Jakarta if device GPS is still initialising
    final lat = pos?.latitude ?? -6.2088;
    final lng = pos?.longitude ?? 106.8456;
    final accuracy = pos?.accuracy ?? 5.0;
    final speed = (pos?.speed ?? 0.0) * 3.6; // m/s to km/h

    // Emulator detection / coordinate normalization (emulator returns California GPS)
    final isOutsideIndonesia = lat > 10 || lat < -15 || lng < 95 || lng > 145;
    final displayDriverLatLng = isOutsideIndonesia ? const LatLng(-6.1980, 106.8450) : LatLng(lat, lng);

    // Active delivery stops and route polyline
    final List<Polyline> polylines = [];
    final List<Marker> mapMarkers = [];

    // Driver's self live GPS marker
    mapMarkers.add(
      Marker(
        point: displayDriverLatLng,
        width: 60,
        height: 60,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(Icons.navigation_rounded, color: Colors.white, size: 22),
          ),
        ),
      ),
    );

    if (tracking.assignedDeliveries.isNotEmpty) {
      final activeDelivery = tracking.assignedDeliveries.firstWhere(
        (d) => d.status == 'EN_ROUTE' || d.status == 'ACCEPTED' || d.status == 'ASSIGNED',
        orElse: () => tracking.assignedDeliveries.first,
      );

      if (activeDelivery.stops.isNotEmpty) {
        for (final s in activeDelivery.stops) {
          if (s.latitude != null && s.longitude != null) {
            final pt = LatLng(s.latitude!, s.longitude!);
            mapMarkers.add(
              ArmadaOsmMap.buildStopMarker(
                sequence: s.sequence,
                name: s.destinationName,
                status: s.status,
                position: pt,
              ),
            );
          }
        }

        if (_roadPolylinePoints != null && _roadPolylinePoints!.isNotEmpty) {
          polylines.add(ArmadaOsmMap.buildRoutePolyline(points: _roadPolylinePoints!));
        } else {
          final List<LatLng> fallbackPoints = [displayDriverLatLng];
          for (final s in activeDelivery.stops) {
            if (s.latitude != null && s.longitude != null) {
              fallbackPoints.add(LatLng(s.latitude!, s.longitude!));
            }
          }
          if (fallbackPoints.length > 1) {
            polylines.add(ArmadaOsmMap.buildRoutePolyline(points: fallbackPoints));
          }
        }
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppTheme.cardBg(context),
        elevation: 0,
        leading: ArmadaSidebarScope.shouldShowMenuButton(context)
            ? const ArmadaDrawerMenuButton()
            : null,
        title: Text(
          'Pelacak GPS & Telemetri',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: AppTheme.textMain(context),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
        children: [
          // GPS Status Header Card (Solid Flat Color, No Gradient)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: tracking.isTracking
                  ? AppTheme.accentTeal
                  : const Color(0xFF334155),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: tracking.isTracking ? AppTheme.statusSuccess : Colors.grey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tracking.isTracking ? 'TRANSMISI AKTIF' : 'TRANSMISI NONAKTIF',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Tersinkron: #${tracking.syncCount}',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  tracking.trackingStatusText,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tracking.lastSyncTime != null
                      ? 'Waktu update: ${tracking.lastSyncTime!.toIso8601String().substring(11, 19)} UTC'
                      : 'Menunggu koneksi GPS pertama...',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Real Interactive OpenStreetMap
          ArmadaOsmMap(
            height: 230,
            initialCenter: displayDriverLatLng,
            initialZoom: 13.0,
            overlayBadgeText: tracking.isTracking ? 'GPS LIVE • OSM PUBLIK' : 'GPS STANDBY',
            circles: [
              CircleMarker(
                point: displayDriverLatLng,
                radius: (accuracy < 12 ? 14.0 : accuracy).clamp(12.0, 50.0).toDouble(),
                useRadiusInMeter: false,
                color: AppTheme.primaryBlue.withValues(alpha: 0.15),
                borderColor: AppTheme.primaryBlue,
                borderStrokeWidth: 1.5,
              ),
            ],
            polylines: polylines,
            markers: mapMarkers,
          ),

          const SizedBox(height: 20),

          // Open-Canvas Typographic Coordinates Grid (No Boxes)
          Text(
            'TELEMETRI LOKASI DEVICE',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSub(context),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildOpenTelemetry(
                  title: 'Latitude',
                  val: lat.toStringAsFixed(6),
                  accentColor: AppTheme.primaryBlue,
                ),
              ),
              Container(width: 1, height: 48, color: AppTheme.borderColor(context)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: _buildOpenTelemetry(
                    title: 'Longitude',
                    val: lng.toStringAsFixed(6),
                    accentColor: AppTheme.accentViolet,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppTheme.borderColor(context)),
          ),
          Row(
            children: [
              Expanded(
                child: _buildOpenTelemetry(
                  title: 'Akurasi GPS',
                  val: '±${accuracy.toStringAsFixed(1)} m',
                  accentColor: AppTheme.accentTeal,
                ),
              ),
              Container(width: 1, height: 48, color: AppTheme.borderColor(context)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: _buildOpenTelemetry(
                    title: 'Kecepatan',
                    val: '${speed.toStringAsFixed(1)} km/h',
                    accentColor: AppTheme.accentSky,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 26),

          // Box-Free Signal & Diagnostics Section
          Text(
            'STATUS SINYAL & DIAGNOSTIK',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              fontSize: 11,
              color: AppTheme.textSub(context),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Satelit Navigasi', style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: AppTheme.textSub(context))),
                Text('Terkunci (Akurat)', style: GoogleFonts.plusJakartaSans(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.accentTeal)),
              ],
            ),
          ),
          Divider(height: 1, color: AppTheme.borderColor(context)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Mode Pembaruan', style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: AppTheme.textSub(context))),
                Text('Interval 15 Detik', style: GoogleFonts.plusJakartaSans(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textMain(context))),
              ],
            ),
          ),
          Divider(height: 1, color: AppTheme.borderColor(context)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Penyedia Peta', style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: AppTheme.textSub(context))),
                Text('OpenStreetMap', style: GoogleFonts.plusJakartaSans(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.primaryBlue)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Action Buttons
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                if (tracking.isTracking) {
                  tracking.stopTracking();
                } else {
                  tracking.startTracking();
                }
              },
              icon: Icon(
                tracking.isTracking ? Icons.pause_circle_outline : Icons.play_circle_outline,
                size: 22,
              ),
              label: Text(
                tracking.isTracking ? 'Jeda Sinkronisasi GPS' : 'Mulai Sinkronisasi GPS Otomatis',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: tracking.isTracking ? AppTheme.statusWarning : AppTheme.statusSuccess,
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => tracking.pingNow(),
              icon: const Icon(Icons.send_rounded, size: 18),
              label: Text(
                'Kirim Ping Lokasi Seketika (Manual)',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpenTelemetry({
    required String title,
    required String val,
    required Color accentColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSub(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          val,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppTheme.textMain(context),
          ),
        ),
      ],
    );
  }
}
