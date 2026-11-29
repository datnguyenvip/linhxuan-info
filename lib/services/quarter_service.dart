import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../models/quarter.dart';
import 'firestore_data_service.dart';

class QuarterService {
  static const String _assetPath = 'assets/data/quarters.json';

  Future<List<Quarter>> loadQuarters() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(FirestoreDataService.quartersCollection)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final quarters = snapshot.docs
            .map((doc) => Quarter.fromJson({
                  'id': doc.data()['id'] ?? doc.id,
                  ...doc.data(),
                }))
            .toList(growable: false);
        quarters.sort(_compareQuarter);
        return quarters;
      }
    } catch (_) {
      // Khi Firebase chưa cấu hình, chưa có mạng hoặc collection chưa tồn tại,
      // tiếp tục dùng dữ liệu đóng gói trong app.
    }

    final jsonString = await rootBundle.loadString(_assetPath);
    final decoded = jsonDecode(jsonString);

    if (decoded is! List) {
      throw const FormatException('quarters.json phải là một danh sách JSON.');
    }

    final quarters = decoded
        .map((item) => Quarter.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList(growable: false);
    quarters.sort(_compareQuarter);
    return quarters;
  }

  int _compareQuarter(Quarter a, Quarter b) {
    int number(String value) =>
        int.tryParse(RegExp(r'\d+').firstMatch(value)?.group(0) ?? '') ?? 9999;
    final byNumber = number(a.id).compareTo(number(b.id));
    return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
  }
}
