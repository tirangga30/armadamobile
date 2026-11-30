import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

/// Fetches actual street-by-street road geometry from public OSRM routing API
/// so GPS polylines follow real roads instead of straight point-to-point lines.
class OsrmRoutingService {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      headers: const {'Accept': 'application/json'},
    ),
  );

  static final Map<String, List<LatLng>> _routeCache = {};

  /// Returns road-following [LatLng] points connecting [waypoints] in order,
  /// or `null` if routing fails or fewer than 2 valid waypoints are provided.
  static Future<List<LatLng>?> fetchRoadRoute(
    List<LatLng> waypoints, {
    Dio? dioOverride,
  }) async {
    final cleaned = _dedupeWaypoints(waypoints);
    if (cleaned.length < 2) return null;

    final cacheKey = cleaned
        .map((p) => '${p.latitude.toStringAsFixed(4)},${p.longitude.toStringAsFixed(4)}')
        .join(';');

    final cached = _routeCache[cacheKey];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    final coordsParam = cleaned
        .map((p) => '${p.longitude.toStringAsFixed(6)},${p.latitude.toStringAsFixed(6)}')
        .join(';');

    final url =
        'https://router.project-osrm.org/route/v1/driving/$coordsParam?overview=full&geometries=geojson';

    try {
      final client = dioOverride ?? _dio;
      final response = await client.get<Map<String, dynamic>>(url);
      final data = response.data;
      if (data == null || data['code'] != 'Ok') return null;

      final routes = data['routes'];
      if (routes is! List || routes.isEmpty) return null;

      final firstRoute = routes.first;
      if (firstRoute is! Map) return null;

      final geometry = firstRoute['geometry'];
      if (geometry is! Map) return null;

      final coordinates = geometry['coordinates'];
      if (coordinates is! List || coordinates.isEmpty) return null;

      final points = <LatLng>[];
      for (final coord in coordinates) {
        if (coord is List && coord.length >= 2) {
          final lng = (coord[0] as num).toDouble();
          final lat = (coord[1] as num).toDouble();
          points.add(LatLng(lat, lng));
        }
      }

      if (points.length >= 2) {
        _routeCache[cacheKey] = points;
        return points;
      }
    } catch (e) {
      debugPrint('OsrmRoutingService notice: $e');
    }

    return null;
  }

  static List<LatLng> _dedupeWaypoints(List<LatLng> waypoints) {
    final result = <LatLng>[];
    for (final pt in waypoints) {
      if (result.isEmpty) {
        result.add(pt);
        continue;
      }
      final prev = result.last;
      final dLat = (pt.latitude - prev.latitude).abs();
      final dLng = (pt.longitude - prev.longitude).abs();
      // Skip virtually identical consecutive coordinates (< ~5m)
      if (dLat > 0.00005 || dLng > 0.00005) {
        result.add(pt);
      }
    }
    return result;
  }
}
