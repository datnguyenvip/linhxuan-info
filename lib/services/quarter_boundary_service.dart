import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class QuarterBoundary {
  final String id;
  final int number;
  final String name;
  final LatLng center;
  final List<LatLng> polygon;

  const QuarterBoundary({
    required this.id,
    required this.number,
    required this.name,
    required this.center,
    required this.polygon,
  });

  factory QuarterBoundary.fromJson(Map<String, dynamic> json) {
    final rawCenter = json['center'] as List<dynamic>? ?? const [];
    final center = rawCenter.length >= 2
        ? LatLng(
            (rawCenter[0] as num).toDouble(),
            (rawCenter[1] as num).toDouble(),
          )
        : const LatLng(10.87138, 106.77912);

    final rawPolygon = json['polygon'] as List<dynamic>? ?? const [];
    final polygon = rawPolygon
        .whereType<List<dynamic>>()
        .where((pair) => pair.length >= 2)
        .map(
          (pair) => LatLng(
            (pair[0] as num).toDouble(),
            (pair[1] as num).toDouble(),
          ),
        )
        .toList(growable: false);

    return QuarterBoundary(
      id: (json['id'] ?? '').toString(),
      number: (json['number'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      center: center,
      polygon: polygon,
    );
  }

  LatLngBounds get bounds {
    if (polygon.isEmpty) {
      return LatLngBounds(center, center);
    }
    return LatLngBounds.fromPoints(polygon);
  }

  /// Kiểm tra một điểm tọa độ có nằm trong đa giác ranh giới khu phố hay không.
  bool containsPoint(LatLng point) {
    if (polygon.length < 3) return false;
    var inside = false;
    final x = point.longitude;
    final y = point.latitude;

    for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final xi = polygon[i].longitude;
      final yi = polygon[i].latitude;
      final xj = polygon[j].longitude;
      final yj = polygon[j].latitude;

      final intersect =
          ((yi > y) != (yj > y)) &&
          (x < (xj - xi) * (y - yi) / ((yj - yi) == 0 ? 1e-12 : (yj - yi)) + xi);
      if (intersect) inside = !inside;
    }

    return inside;
  }
}

class QuarterBoundaryService {
  QuarterBoundaryService._();

  static const String _assetPath = 'assets/data/quarter_boundaries.json';
  static const String googleMyMapsId = '1siRemkCoWRb51wpkhHGD6dq1K7t3mW4';
  static const LatLng wardCenter = LatLng(10.87138, 106.7745);

  static List<QuarterBoundary>? _cache;

  static String googleMyMapsViewerUrl({LatLng? center, int zoom = 15}) {
    final target = center ?? wardCenter;
    return 'https://www.google.com/maps/d/viewer?hl=vi'
        '&mid=$googleMyMapsId'
        '&ll=${target.latitude}%2C${target.longitude}'
        '&z=$zoom';
  }

  static Future<List<QuarterBoundary>> loadAll() async {
    if (_cache != null) return _cache!;

    final raw = await rootBundle.loadString(_assetPath);
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('quarter_boundaries.json phải là danh sách.');
    }

    final items = decoded
        .map((e) => QuarterBoundary.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(growable: false);
    _cache = items;
    return items;
  }

  static Future<QuarterBoundary?> findByQuarterIdOrName(String value) async {
    final number = extractQuarterNumber(value);
    if (number == null) return null;
    final all = await loadAll();
    for (final item in all) {
      if (item.number == number) return item;
    }
    return null;
  }

  static int? extractQuarterNumber(String value) {
    final match = RegExp(r'\d+').firstMatch(value);
    if (match == null) return null;
    return int.tryParse(match.group(0) ?? '');
  }

  static LatLngBounds computeCombinedBounds(List<QuarterBoundary> boundaries) {
    final points = <LatLng>[];
    for (final b in boundaries) {
      if (b.polygon.isNotEmpty) {
        points.addAll(b.polygon);
      } else {
        points.add(b.center);
      }
    }
    if (points.isEmpty) {
      return LatLngBounds(wardCenter, wardCenter);
    }
    return LatLngBounds.fromPoints(points);
  }
}
