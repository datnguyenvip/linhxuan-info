import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../models/hydrant.dart';
import 'firestore_data_service.dart';

class HydrantRepository {
  HydrantRepository._();

  static Future<List<Hydrant>> getAll() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(FirestoreDataService.hydrantsCollection)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final items = snapshot.docs
            .map((doc) => Hydrant.fromJson({
                  'id': doc.data()['id'] ?? doc.id,
                  ...doc.data(),
                }))
            .where((h) => h.latitude != 0 && h.longitude != 0)
            .toList();
        return items;
      }
    } catch (_) {
      // Fallback sang dữ liệu đóng gói khi Firebase chưa sẵn sàng.
    }

    final raw = await rootBundle.loadString('assets/data/hydrants.json');
    final decoded = jsonDecode(raw);
    final rows = decoded is List ? decoded : decoded['items'] as List<dynamic>;

    return rows
        .whereType<Map>()
        .map((row) => Hydrant.fromJson(Map<String, dynamic>.from(row)))
        .where((h) => h.latitude != 0 && h.longitude != 0)
        .toList();
  }

  static Future<List<Hydrant>> search(String query) async {
    final items = await getAll();
    final normalized = query.toLowerCase().trim().replaceAll('-', '').replaceAll(' ', '');
    if (normalized.isEmpty) return items.take(20).toList();
    return items.where((h) => h.searchText.contains(normalized)).toList();
  }
}
