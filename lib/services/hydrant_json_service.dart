import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:linhxuan_smart_map/models/hydrant.dart';

class HydrantJsonService {
  HydrantJsonService._();

  static Future<List<Hydrant>> loadHydrants() async {
    final raw = await rootBundle.loadString('assets/data/hydrants.json');
    final List<dynamic> data = jsonDecode(raw) as List<dynamic>;

    return data
        .map((item) {
          final json = item as Map<String, dynamic>;

          return Hydrant(
            id: _text(json['id']),
            code: _text(json['code'] ?? json['ma_tru']),
            name: _text(json['name'] ?? json['ten_hien_thi']),
            address: _text(json['address'] ?? json['dia_chi']),
            quarter: _text(json['quarter'] ?? json['khu_pho']),
            type: _text(json['type'] ?? json['loai_tru']),
            status: _text(json['status'] ?? json['tinh_trang']),
            priority: _text(
              json['priority'] ?? json['muc_uu_tien'],
              fallback: 'Thấp',
            ),
            latitude: _number(json['latitude']),
            longitude: _number(json['longitude']),
            managementUnit: _text(
              json['managementUnit'] ?? json['don_vi_quan_ly'],
            ),
            personInCharge: _text(
              json['personInCharge'] ?? json['nguoi_phu_trach'],
            ),
            phone: _text(json['phone'] ?? json['sdt_phu_trach']),
            note: _text(json['note'] ?? json['ghi_chu']),
            photos: _photos(
              json['photos'] ?? json['imageUrl'] ?? json['anh_hien_truong'],
            ),
          );
        })
        .where((hydrant) {
          return hydrant.latitude != 0 && hydrant.longitude != 0;
        })
        .toList();
  }

  static String _text(dynamic value, {String fallback = 'Chưa cập nhật'}) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  static double _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static List<String> _photos(dynamic value) {
    if (value == null) return const ['assets/images/logo_linh_xuan.png'];

    if (value is List) {
      final result = value
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();

      return result.isEmpty
          ? const ['assets/images/logo_linh_xuan.png']
          : result;
    }

    final text = value.toString().trim();

    return text.isEmpty ? const ['assets/images/logo_linh_xuan.png'] : [text];
  }
}
