import 'package:cloud_firestore/cloud_firestore.dart';

class WardPostStatus {
  WardPostStatus._();

  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
}

class WardPostCategories {
  WardPostCategories._();

  static const List<String> all = [
    'Cho thuê phòng trọ',
    'Bán nhà / Đất',
    'Tuyển dụng / Tìm việc',
    'Mua bán / Rao vặt',
    'Thông tin cộng đồng',
  ];
}

class WardPost {
  final String id;
  final String category;
  final String content;
  final String quarter;
  final String contactPhone;
  final String authorName;
  final List<String> imagesBase64;
  final String status;
  final DateTime? createdAt;
  final DateTime? reviewedAt;
  final String reviewNote;

  const WardPost({
    required this.id,
    required this.category,
    required this.content,
    this.quarter = '',
    this.contactPhone = '',
    this.authorName = '',
    this.imagesBase64 = const [],
    this.status = WardPostStatus.pending,
    this.createdAt,
    this.reviewedAt,
    this.reviewNote = '',
  });

  factory WardPost.fromMap(String id, Map<String, dynamic> map) {
    return WardPost(
      id: id,
      category: _text(map['category'], fallback: 'Thông tin cộng đồng'),
      content: _text(map['content']),
      quarter: _text(map['quarter']),
      contactPhone: _text(map['contactPhone']),
      authorName: _text(map['authorName'], fallback: 'Người dân Linh Xuân'),
      imagesBase64: _stringList(map['imagesBase64']),
      status: _text(map['status'], fallback: WardPostStatus.pending),
      createdAt: _parseDate(map['createdAt']),
      reviewedAt: _parseDate(map['reviewedAt']),
      reviewNote: _text(map['reviewNote']),
    );
  }

  static String _text(dynamic value, {String fallback = ''}) {
    final text = (value ?? '').toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
