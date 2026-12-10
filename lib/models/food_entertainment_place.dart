import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum PlaceSection {
  foodEntertainment(
    'Ăn uống - Giải trí',
    'assets/data/food_entertainment_places.json',
    'P. Linh Xuân & lân cận ≤ 5km • Nguồn Google & cộng đồng',
    'Thêm quán',
    'Đề xuất quán',
    Color(0xFFE65100),
    Color(0xFFFFF3E0),
    Icons.restaurant_menu_rounded,
  ),
  healthEducation(
    'Sức khỏe - Giáo dục',
    'assets/data/health_education_places.json',
    'Bệnh viện, phòng khám, nhà thuốc, trường học (P. Linh Xuân & ≤ 5km)',
    'Thêm cơ sở',
    'Đề xuất cơ sở',
    Color(0xFF00796B),
    Color(0xFFE0F2F1),
    Icons.local_hospital_rounded,
  ),
  shopping(
    'Mua sắm',
    'assets/data/shopping_places.json',
    'Chợ, siêu thị, cửa hàng tiện lợi & tạp hóa (P. Linh Xuân & ≤ 5km)',
    'Thêm điểm bán',
    'Đề xuất điểm bán',
    Color(0xFF1565C0),
    Color(0xFFE3F2FD),
    Icons.shopping_bag_rounded,
  );

  final String title;
  final String assetPath;
  final String bannerText;
  final String addButtonShortLabel;
  final String addFabLabel;
  final Color accentColor;
  final Color bannerBgColor;
  final IconData bannerIcon;

  const PlaceSection(
    this.title,
    this.assetPath,
    this.bannerText,
    this.addButtonShortLabel,
    this.addFabLabel,
    this.accentColor,
    this.bannerBgColor,
    this.bannerIcon,
  );

  List<FoodEntertainmentCategory> get categories =>
      FoodEntertainmentCategory.values
          .where((c) => c.section == this)
          .toList(growable: false);
}

enum FoodEntertainmentCategory {
  // Ăn uống - Giải trí
  quanAn('quan_an', 'Quán ăn', Icons.restaurant_rounded, Color(0xFFE65100),
      PlaceSection.foodEntertainment),
  quanNhau('quan_nhau', 'Quán nhậu', Icons.sports_bar_rounded,
      Color(0xFFD84315), PlaceSection.foodEntertainment),
  karaoke('karaoke', 'Karaoke', Icons.mic_rounded, Color(0xFF7B1FA2),
      PlaceSection.foodEntertainment),
  caPhe('ca_phe', 'Cà phê', Icons.local_cafe_rounded, Color(0xFF5D4037),
      PlaceSection.foodEntertainment),
  traSua('tra_sua', 'Trà sữa', Icons.local_drink_rounded, Color(0xFFC2185B),
      PlaceSection.foodEntertainment),
  giaiTri('giai_tri', 'Giải trí', Icons.local_activity_rounded,
      Color(0xFF00838F), PlaceSection.foodEntertainment),

  // Sức khỏe - Giáo dục
  benhVien('benh_vien', 'Bệnh viện', Icons.local_hospital_rounded,
      Color(0xFFC62828), PlaceSection.healthEducation),
  tramYTe('tram_y_te', 'Trạm y tế', Icons.medical_services_rounded,
      Color(0xFF00897B), PlaceSection.healthEducation),
  phongKham('phong_kham', 'Phòng khám', Icons.healing_rounded,
      Color(0xFF1565C0), PlaceSection.healthEducation),
  thuY('thu_y', 'Thú y', Icons.pets_rounded, Color(0xFF6A1B9A),
      PlaceSection.healthEducation),
  nhaThuoc('nha_thuoc', 'Nhà thuốc', Icons.medication_rounded,
      Color(0xFF2E7D32), PlaceSection.healthEducation),
  mamNon('mam_non', 'Mầm non / Nhóm trẻ', Icons.child_care_rounded,
      Color(0xFFEF6C00), PlaceSection.healthEducation),
  truongHoc('truong_hoc', 'Tiểu học - THPT', Icons.school_rounded,
      Color(0xFF283593), PlaceSection.healthEducation),

  // Mua sắm
  cho('cho', 'Chợ', Icons.storefront_rounded, Color(0xFF2E7D32),
      PlaceSection.shopping),
  sieuThi('sieu_thi', 'Siêu thị', Icons.shopping_cart_rounded,
      Color(0xFF1565C0), PlaceSection.shopping),
  tienLoi('tien_loi', 'Cửa hàng tiện lợi', Icons.local_convenience_store_rounded,
      Color(0xFFE65100), PlaceSection.shopping),
  tapHoa('tap_hoa', 'Tạp hóa', Icons.store_rounded, Color(0xFF6D4C41),
      PlaceSection.shopping);

  final String key;
  final String label;
  final IconData icon;
  final Color color;
  final PlaceSection section;

  const FoodEntertainmentCategory(
    this.key,
    this.label,
    this.icon,
    this.color,
    this.section,
  );

  static FoodEntertainmentCategory fromKey(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final value in values) {
      if (value.key == normalized) return value;
    }
    return FoodEntertainmentCategory.quanAn;
  }
}

class FoodPlaceStatus {
  FoodPlaceStatus._();

  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
}

class FoodReportType {
  FoodReportType._();

  static const String closed = 'closed';
  static const String changedAddress = 'changed_address';
  static const String changedPhone = 'changed_phone';
  static const String other = 'other';

  static String labelOf(String type) {
    switch (type) {
      case closed:
        return 'Quán đã đóng cửa';
      case changedAddress:
        return 'Thay đổi địa chỉ';
      case changedPhone:
        return 'Thay đổi số điện thoại';
      default:
        return 'Thông tin khác cần cập nhật';
    }
  }
}

class FoodEntertainmentPlace {
  final String id;
  final String name;
  final FoodEntertainmentCategory category;
  final String address;
  final String phone;
  final bool inWard;
  final double distanceKm;
  final String note;
  final String hours;
  final double? lat;
  final double? lng;
  final String status;
  final bool isClosed;
  final String submittedBy;
  final DateTime? createdAt;
  final bool fromFirestore;

  const FoodEntertainmentPlace({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.phone,
    required this.inWard,
    required this.distanceKm,
    required this.note,
    this.hours = '',
    this.lat,
    this.lng,
    this.status = FoodPlaceStatus.approved,
    this.isClosed = false,
    this.submittedBy = '',
    this.createdAt,
    this.fromFirestore = false,
  });

  factory FoodEntertainmentPlace.fromJson(Map<String, dynamic> json) {
    return FoodEntertainmentPlace(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString().trim(),
      category: FoodEntertainmentCategory.fromKey(
        (json['category'] ?? '').toString(),
      ),
      address: (json['address'] ?? '').toString().trim(),
      phone: (json['phone'] ?? '').toString().trim(),
      inWard: json['inWard'] == true,
      distanceKm: (json['distanceKm'] is num)
          ? (json['distanceKm'] as num).toDouble()
          : 0.0,
      note: (json['note'] ?? '').toString().trim(),
      hours: (json['hours'] ?? '').toString().trim(),
      lat: (json['lat'] is num) ? (json['lat'] as num).toDouble() : null,
      lng: (json['lng'] is num) ? (json['lng'] as num).toDouble() : null,
      status: (json['status'] ?? FoodPlaceStatus.approved).toString(),
      isClosed: json['isClosed'] == true,
      submittedBy: (json['submittedBy'] ?? '').toString().trim(),
      fromFirestore: false,
    );
  }

  factory FoodEntertainmentPlace.fromFirestore(
    String docId,
    Map<String, dynamic> data,
  ) {
    final rawCreatedAt = data['createdAt'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    }
    return FoodEntertainmentPlace(
      id: docId,
      name: (data['name'] ?? '').toString().trim(),
      category: FoodEntertainmentCategory.fromKey(
        (data['category'] ?? '').toString(),
      ),
      address: (data['address'] ?? '').toString().trim(),
      phone: (data['phone'] ?? '').toString().trim(),
      inWard: data['inWard'] == true,
      distanceKm: (data['distanceKm'] is num)
          ? (data['distanceKm'] as num).toDouble()
          : 0.0,
      note: (data['note'] ?? '').toString().trim(),
      hours: (data['hours'] ?? '').toString().trim(),
      lat: (data['lat'] is num) ? (data['lat'] as num).toDouble() : null,
      lng: (data['lng'] is num) ? (data['lng'] as num).toDouble() : null,
      status: (data['status'] ?? FoodPlaceStatus.approved).toString(),
      isClosed: data['isClosed'] == true,
      submittedBy: (data['submittedBy'] ?? '').toString().trim(),
      createdAt: parsedCreatedAt,
      fromFirestore: true,
    );
  }

  Map<String, dynamic> toFirestoreMap({bool includeCreatedAt = false}) {
    return {
      'name': name.trim(),
      'category': category.key,
      'address': address.trim(),
      'phone': phone.trim(),
      'inWard': inWard,
      'distanceKm': distanceKm,
      'note': note.trim(),
      if (hours.trim().isNotEmpty) 'hours': hours.trim(),
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      'status': status,
      'isClosed': isClosed,
      'submittedBy': submittedBy.trim(),
      if (includeCreatedAt) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  FoodEntertainmentPlace copyWith({
    String? id,
    String? name,
    FoodEntertainmentCategory? category,
    String? address,
    String? phone,
    bool? inWard,
    double? distanceKm,
    String? note,
    String? hours,
    double? lat,
    double? lng,
    String? status,
    bool? isClosed,
    String? submittedBy,
    DateTime? createdAt,
    bool? fromFirestore,
  }) {
    return FoodEntertainmentPlace(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      inWard: inWard ?? this.inWard,
      distanceKm: distanceKm ?? this.distanceKm,
      note: note ?? this.note,
      hours: hours ?? this.hours,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      status: status ?? this.status,
      isClosed: isClosed ?? this.isClosed,
      submittedBy: submittedBy ?? this.submittedBy,
      createdAt: createdAt ?? this.createdAt,
      fromFirestore: fromFirestore ?? this.fromFirestore,
    );
  }

  String get areaBadgeText {
    if (inWard) return 'Trong Phường Linh Xuân';
    if (distanceKm <= 0) return 'Lân cận ≤ 5 km';
    final dist = distanceKm == distanceKm.roundToDouble()
        ? distanceKm.toStringAsFixed(0)
        : distanceKm.toStringAsFixed(1);
    return 'Lân cận ~$dist km';
  }

  bool get hasCoordinates => lat != null && lng != null;

  String get dialPhone => phone.replaceAll(RegExp(r'[^0-9+]'), '');

  bool get hasPhone => dialPhone.isNotEmpty;
}

class FoodPlaceReview {
  final String id;
  final String placeId;
  final String placeName;
  final int rating;
  final String comment;
  final String reviewerName;
  final DateTime? createdAt;

  const FoodPlaceReview({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.rating,
    required this.comment,
    required this.reviewerName,
    this.createdAt,
  });

  factory FoodPlaceReview.fromFirestore(
    String docId,
    Map<String, dynamic> data,
  ) {
    final rawCreatedAt = data['createdAt'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    }
    final rawRating = data['rating'];
    final rating = rawRating is num ? rawRating.toInt().clamp(1, 5) : 5;
    return FoodPlaceReview(
      id: docId,
      placeId: (data['placeId'] ?? '').toString(),
      placeName: (data['placeName'] ?? '').toString(),
      rating: rating,
      comment: (data['comment'] ?? '').toString().trim(),
      reviewerName: (data['reviewerName'] ?? '').toString().trim(),
      createdAt: parsedCreatedAt,
    );
  }
}

class FoodPlaceReport {
  final String id;
  final String placeId;
  final String placeName;
  final String reportType;
  final String suggestedAddress;
  final String suggestedPhone;
  final String details;
  final String reporterName;
  final String status;
  final DateTime? createdAt;

  const FoodPlaceReport({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.reportType,
    required this.suggestedAddress,
    required this.suggestedPhone,
    required this.details,
    required this.reporterName,
    required this.status,
    this.createdAt,
  });

  factory FoodPlaceReport.fromFirestore(
    String docId,
    Map<String, dynamic> data,
  ) {
    final rawCreatedAt = data['createdAt'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    }
    return FoodPlaceReport(
      id: docId,
      placeId: (data['placeId'] ?? '').toString(),
      placeName: (data['placeName'] ?? '').toString(),
      reportType: (data['reportType'] ?? FoodReportType.other).toString(),
      suggestedAddress: (data['suggestedAddress'] ?? '').toString().trim(),
      suggestedPhone: (data['suggestedPhone'] ?? '').toString().trim(),
      details: (data['details'] ?? '').toString().trim(),
      reporterName: (data['reporterName'] ?? '').toString().trim(),
      status: (data['status'] ?? 'pending').toString(),
      createdAt: parsedCreatedAt,
    );
  }
}
