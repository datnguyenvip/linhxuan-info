import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../models/app_contact_settings.dart';
import '../models/government_place.dart';

class FirestoreDataService {
  FirestoreDataService._();

  static final FirebaseFirestore db = FirebaseFirestore.instance;

  static const String hydrantsCollection = 'hydrants';
  static const String quartersCollection = 'quarters';
  static const String governmentCollection = 'government_places';
  static const String settingsCollection = 'app_settings';
  static const String anttDocument = 'anttt';

  static const List<GovernmentPlace> fallbackGovernmentPlaces = [
    GovernmentPlace(
      id: 'ubnd-linh-xuan',
      name: 'UBND Phường Linh Xuân',
      address: 'Số 1262 đường Kha Vạn Cân, Khu phố 15 (Khu phố 50 cũ), phường Linh Xuân, TP.HCM',
      latitude: 10.8644444444,
      longitude: 106.7614722222,
    ),
    GovernmentPlace(
      id: 'cong-an-hanh-chinh-cong',
      name: 'Công an Phường Linh Xuân (Dịch vụ Hành chính công)',
      address: '81 Hoàng Cầm, phường Linh Xuân, TP.HCM',
      phone: '02838975500',
      latitude: 10.8785277778,
      longitude: 106.7665277778,
    ),
    GovernmentPlace(
      id: 'cong-an-phong-chong-toi-pham',
      name: 'Công an Phường Linh Xuân (Phòng chống tội phạm)',
      address: '49 Hoàng Cầm, phường Linh Xuân, TP.HCM',
      latitude: 10.8766666667,
      longitude: 106.7661388889,
    ),
  ];

  static const AppContactSettings fallbackAntt = AppContactSettings(
    dutyTitle: 'Công an Phường Linh Xuân (Dịch vụ Hành chính công)',
    dutyAddress: '81 Hoàng Cầm, phường Linh Xuân, TP.HCM',
    dutyPhone: '02838975500',
    latitude: 10.8785277778,
    longitude: 106.7665277778,
  );

  static Future<List<Map<String, dynamic>>> loadCollectionMaps(
    String collection,
  ) async {
    final snapshot = await db.collection(collection).get();
    return snapshot.docs
        .map((doc) => <String, dynamic>{
              '_docId': doc.id,
              ...doc.data(),
            })
        .toList(growable: false);
  }

  static Future<List<GovernmentPlace>> loadGovernmentPlaces() async {
    try {
      final snapshot = await db.collection(governmentCollection).get();
      if (snapshot.docs.isEmpty) return fallbackGovernmentPlaces;

      final items = snapshot.docs
          .map((doc) => GovernmentPlace.fromMap(doc.id, doc.data()))
          .toList();
      items.sort((a, b) => a.name.compareTo(b.name));
      return items;
    } catch (_) {
      return fallbackGovernmentPlaces;
    }
  }

  static Future<AppContactSettings> loadAnttSettings() async {
    try {
      final doc = await db.collection(settingsCollection).doc(anttDocument).get();
      if (!doc.exists || doc.data() == null) return fallbackAntt;
      return AppContactSettings.fromMap(doc.data()!);
    } catch (_) {
      return fallbackAntt;
    }
  }

  static Future<void> saveAnttSettings(AppContactSettings settings) {
    return db
        .collection(settingsCollection)
        .doc(anttDocument)
        .set(settings.toMap(), SetOptions(merge: true));
  }

  static Future<void> saveGovernmentPlace(GovernmentPlace place) {
    final docId = place.id.trim().isEmpty
        ? _safeId(place.name)
        : _safeId(place.id);
    return db
        .collection(governmentCollection)
        .doc(docId)
        .set(place.toMap(), SetOptions(merge: true));
  }

  static Future<void> deleteGovernmentPlace(String id) {
    return db.collection(governmentCollection).doc(id).delete();
  }

  static Future<bool> hasRemoteData() async {
    final results = await Future.wait([
      db.collection(hydrantsCollection).limit(1).get(),
      db.collection(quartersCollection).limit(1).get(),
      db.collection(governmentCollection).limit(1).get(),
    ]);
    return results.any((snapshot) => snapshot.docs.isNotEmpty);
  }

  static Future<void> seedFromBundledAssets() async {
    if (await hasRemoteData()) {
      throw StateError(
        'Firebase đã có dữ liệu. Chức năng khởi tạo chỉ dùng một lần.',
      );
    }

    final hydrantsRaw = await rootBundle.loadString('assets/data/hydrants.json');
    final quartersRaw = await rootBundle.loadString('assets/data/quarters.json');

    final hydrantsDecoded = jsonDecode(hydrantsRaw);
    final quartersDecoded = jsonDecode(quartersRaw);

    final hydrants = hydrantsDecoded is List
        ? hydrantsDecoded
        : (hydrantsDecoded as Map<String, dynamic>)['items'] as List<dynamic>;
    final quarters = quartersDecoded as List<dynamic>;

    final writes = <Future<void>>[];

    for (var i = 0; i < hydrants.length; i++) {
      final row = Map<String, dynamic>.from(hydrants[i] as Map);
      final rawId = (row['id'] ?? row['ma_tru'] ?? row['code'] ?? 'hydrant-$i')
          .toString();
      writes.add(
        db
            .collection(hydrantsCollection)
            .doc(_safeId(rawId))
            .set(row, SetOptions(merge: true)),
      );
    }

    for (var i = 0; i < quarters.length; i++) {
      final row = Map<String, dynamic>.from(quarters[i] as Map);
      final rawId = (row['id'] ?? 'KP-${i + 1}').toString();
      writes.add(
        db
            .collection(quartersCollection)
            .doc(_safeId(rawId))
            .set(row, SetOptions(merge: true)),
      );
    }

    for (final place in fallbackGovernmentPlaces) {
      writes.add(saveGovernmentPlace(place));
    }

    writes.add(saveAnttSettings(fallbackAntt));

    await Future.wait(writes);
  }

  static String safeDocumentId(String input) => _safeId(input);

  static String _safeId(String value) {
    final cleaned = value
        .trim()
        .replaceAll('/', '-')
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'-+'), '-');
    return cleaned.isEmpty
        ? DateTime.now().microsecondsSinceEpoch.toString()
        : cleaned;
  }
}
