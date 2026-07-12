import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/hydrant.dart';

class HydrantRepository {
  HydrantRepository._();

  static List<Hydrant>? _cache;

  static Future<List<Hydrant>> getAll() async {
    if (_cache != null) return _cache!;

    final raw = await rootBundle.loadString('assets/data/hydrants.json');
    final decoded = jsonDecode(raw);
    final rows = decoded is List ? decoded : decoded['items'] as List<dynamic>;

    _cache = rows
        .whereType<Map>()
        .map((row) => Hydrant.fromJson(Map<String, dynamic>.from(row)))
        .where((h) => h.latitude != 0 && h.longitude != 0)
        .toList();

    return _cache!;
  }

  static Future<List<Hydrant>> search(String query) async {
    final items = await getAll();
    final normalized = query.toLowerCase().trim().replaceAll('-', '').replaceAll(' ', '');
    if (normalized.isEmpty) return items.take(20).toList();
    return items.where((h) => h.searchText.contains(normalized)).toList();
  }
}
