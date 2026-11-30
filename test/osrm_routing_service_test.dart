import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:armada_mobile/core/services/osrm_routing_service.dart';

class _MockOsrmAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = jsonEncode({
      'code': 'Ok',
      'routes': [
        {
          'geometry': {
            'type': 'LineString',
            'coordinates': [
              [106.8450, -6.1980],
              [106.8600, -6.1950],
              [106.8900, -6.1920],
              [106.9400, -6.1950],
            ],
          },
        },
      ],
    });

    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('OsrmRoutingService parses OSRM GeoJSON road polyline coordinates', () async {
    final dio = Dio()..httpClientAdapter = _MockOsrmAdapter();
    final points = await OsrmRoutingService.fetchRoadRoute(
      const [
        LatLng(-6.1980, 106.8450),
        LatLng(-6.1950, 106.9400),
      ],
      dioOverride: dio,
    );

    expect(points, isNotNull);
    expect(points!.length, 4);
    expect(points.first.latitude, closeTo(-6.1980, 0.0001));
    expect(points.first.longitude, closeTo(106.8450, 0.0001));
    expect(points.last.latitude, closeTo(-6.1950, 0.0001));
    expect(points.last.longitude, closeTo(106.9400, 0.0001));
  });

  test('OsrmRoutingService returns null for single waypoint', () async {
    final points = await OsrmRoutingService.fetchRoadRoute(
      const [LatLng(-6.1980, 106.8450)],
    );
    expect(points, isNull);
  });
}
