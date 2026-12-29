import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../models/food_entertainment_place.dart';
import 'firestore_data_service.dart';
import 'ward_post_service.dart';

class FoodEntertainmentService {
  FoodEntertainmentService._();

  static const String placesCollection = 'food_places';
  static const String reviewsCollection = 'food_reviews';
  static const String reportsCollection = 'food_reports';

  static CollectionReference<Map<String, dynamic>> get _placesRef =>
      FirestoreDataService.db.collection(placesCollection);

  static CollectionReference<Map<String, dynamic>> get _reviewsRef =>
      FirestoreDataService.db.collection(reviewsCollection);

  static CollectionReference<Map<String, dynamic>> get _reportsRef =>
      FirestoreDataService.db.collection(reportsCollection);

  static final Map<PlaceSection, List<FoodEntertainmentPlace>> _cachedBySection =
      {};

  static Future<List<FoodEntertainmentPlace>> loadBundledPlaces({
    PlaceSection? section,
  }) async {
    if (section != null) {
      final cached = _cachedBySection[section];
      if (cached != null) return cached;
      final raw = await rootBundle.loadString(section.assetPath);
      final decoded = jsonDecode(raw) as List<dynamic>;
      final parsed = decoded
          .whereType<Map<String, dynamic>>()
          .map(FoodEntertainmentPlace.fromJson)
          .toList(growable: false);
      _cachedBySection[section] = parsed;
      return parsed;
    }

    final all = <FoodEntertainmentPlace>[];
    for (final s in PlaceSection.values) {
      all.addAll(await loadBundledPlaces(section: s));
    }
    return all;
  }

  /// Tải danh sách địa điểm công khai theo nhóm (Ăn uống - Giải trí, Sức khỏe -
  /// Giáo dục, Mua sắm): kết hợp dữ liệu sẵn có trong app + địa điểm mới được
  /// Admin duyệt + các cập nhật (đổi địa chỉ, đổi SĐT, đóng cửa) từ Firebase.
  static Future<List<FoodEntertainmentPlace>> loadPublicPlaces({
    PlaceSection section = PlaceSection.foodEntertainment,
  }) async {
    final bundled = await loadBundledPlaces(section: section);
    final map = <String, FoodEntertainmentPlace>{
      for (final p in bundled) p.id: p,
    };

    try {
      final snap = await _placesRef
          .where('status', isEqualTo: FoodPlaceStatus.approved)
          .get();
      for (final doc in snap.docs) {
        final place = FoodEntertainmentPlace.fromFirestore(doc.id, doc.data());
        if (place.category.section == section) {
          map[place.id] = place;
        }
      }
    } catch (_) {
      // Nếu mất mạng hoặc chưa deploy rules vẫn hiển thị dữ liệu offline sẵn có.
    }

    return map.values.where((p) => !p.isClosed).toList(growable: false);
  }

  /// Người dùng đề xuất thêm quán mới -> gửi lên Firebase với status = pending
  /// để Admin xem xét và duyệt.
  static Future<void> submitNewPlace({
    required String name,
    required FoodEntertainmentCategory category,
    required String address,
    required String phone,
    required bool inWard,
    required double distanceKm,
    required String note,
    required String submittedBy,
  }) async {
    final trimmedName = name.trim();
    final trimmedAddress = address.trim();
    if (trimmedName.length < 2) {
      throw ArgumentError('Vui lòng nhập tên quán (ít nhất 2 ký tự).');
    }
    if (trimmedAddress.length < 5) {
      throw ArgumentError('Vui lòng nhập địa chỉ cụ thể (ít nhất 5 ký tự).');
    }
    if (!inWard && (distanceKm < 0 || distanceKm > 5)) {
      throw ArgumentError('Khoảng cách lân cận phải nằm trong phạm vi 0 - 5 km.');
    }
    if (WardPostService.containsProhibitedContent(
      '$trimmedName $trimmedAddress $note $submittedBy',
    )) {
      throw ArgumentError(
        'Nội dung chứa từ ngữ vi phạm Quy tắc cộng đồng. Vui lòng kiểm tra lại.',
      );
    }

    await _placesRef.add({
      'name': trimmedName,
      'category': category.key,
      'address': trimmedAddress,
      'phone': phone.trim(),
      'inWard': inWard,
      'distanceKm': inWard ? 0.0 : distanceKm,
      'note': note.trim(),
      'submittedBy':
          submittedBy.trim().isEmpty ? 'Người dân Linh Xuân' : submittedBy.trim(),
      'status': FoodPlaceStatus.pending,
      'isClosed': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Người dùng gửi phản ánh / đánh giá cho quán ngay trên app.
  static Future<void> submitReview({
    required String placeId,
    required String placeName,
    required int rating,
    required String comment,
    required String reviewerName,
  }) async {
    final trimmedComment = comment.trim();
    if (rating < 1 || rating > 5) {
      throw ArgumentError('Vui lòng chọn số sao từ 1 đến 5.');
    }
    if (trimmedComment.length < 3) {
      throw ArgumentError('Nội dung phản ánh/đánh giá cần ít nhất 3 ký tự.');
    }
    if (trimmedComment.length > 800) {
      throw ArgumentError('Nội dung không được vượt quá 800 ký tự.');
    }
    if (WardPostService.containsProhibitedContent(
      '$trimmedComment $reviewerName',
    )) {
      throw ArgumentError(
        'Nhận xét chứa từ ngữ vi phạm Quy tắc cộng đồng. Vui lòng chỉnh sửa lại.',
      );
    }

    await _reviewsRef.add({
      'placeId': placeId,
      'placeName': placeName.trim(),
      'rating': rating,
      'comment': trimmedComment,
      'reviewerName': reviewerName.trim().isEmpty
          ? 'Người dân Linh Xuân'
          : reviewerName.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Theo dõi tất cả đánh giá để tính điểm trung bình cho từng quán.
  static Stream<List<FoodPlaceReview>> watchAllReviews() {
    return _reviewsRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => FoodPlaceReview.fromFirestore(d.id, d.data()))
          .toList();
      list.sort((a, b) {
        final at = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bt = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bt.compareTo(at);
      });
      return list;
    });
  }

  /// Người dùng gửi báo cáo quán đã đóng cửa / đổi địa chỉ / đổi SĐT -> gửi về Admin.
  static Future<void> submitReport({
    required String placeId,
    required String placeName,
    required String reportType,
    required String suggestedAddress,
    required String suggestedPhone,
    required String details,
    required String reporterName,
  }) async {
    final trimmedDetails = details.trim();
    final trimmedAddress = suggestedAddress.trim();
    final trimmedPhone = suggestedPhone.trim();

    if (reportType == FoodReportType.changedAddress && trimmedAddress.isEmpty) {
      throw ArgumentError('Vui lòng nhập địa chỉ mới của quán.');
    }
    if (reportType == FoodReportType.changedPhone && trimmedPhone.isEmpty) {
      throw ArgumentError('Vui lòng nhập số điện thoại mới của quán.');
    }
    if (reportType == FoodReportType.other && trimmedDetails.length < 3) {
      throw ArgumentError('Vui lòng nhập nội dung cần báo cáo.');
    }

    await _reportsRef.add({
      'placeId': placeId,
      'placeName': placeName.trim(),
      'reportType': reportType,
      'suggestedAddress': trimmedAddress,
      'suggestedPhone': trimmedPhone,
      'details': trimmedDetails,
      'reporterName': reporterName.trim().isEmpty
          ? 'Người dân Linh Xuân'
          : reporterName.trim(),
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== ADMIN OPERATIONS ====================

  static Stream<List<FoodEntertainmentPlace>> watchAllPlacesForAdmin() {
    return _placesRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => FoodEntertainmentPlace.fromFirestore(d.id, d.data()))
          .toList();
      list.sort((a, b) {
        final at = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bt = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bt.compareTo(at);
      });
      return list;
    });
  }

  static Stream<List<FoodPlaceReport>> watchReportsForAdmin() {
    return _reportsRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => FoodPlaceReport.fromFirestore(d.id, d.data()))
          .toList();
      list.sort((a, b) {
        final at = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bt = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bt.compareTo(at);
      });
      return list;
    });
  }

  static Future<void> approvePlace(String placeId) {
    return _placesRef.doc(placeId).update({
      'status': FoodPlaceStatus.approved,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> rejectPlace(String placeId) {
    return _placesRef.doc(placeId).update({
      'status': FoodPlaceStatus.rejected,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> deletePlace(String placeId) {
    return _placesRef.doc(placeId).delete();
  }

  /// Admin thêm trực tiếp hoặc lưu chỉnh sửa (địa chỉ, SĐT, đóng cửa...) cho bất kỳ quán nào
  /// (kể cả quán có sẵn trong assets/data/food_entertainment_places.json).
  static Future<void> upsertPlaceByAdmin(FoodEntertainmentPlace place) async {
    final docRef = place.id.isEmpty ? _placesRef.doc() : _placesRef.doc(place.id);
    await docRef.set(
      {
        'name': place.name.trim(),
        'category': place.category.key,
        'address': place.address.trim(),
        'phone': place.phone.trim(),
        'inWard': place.inWard,
        'distanceKm': place.inWard ? 0.0 : place.distanceKm,
        'note': place.note.trim(),
        'submittedBy':
            place.submittedBy.trim().isEmpty ? 'Admin' : place.submittedBy.trim(),
        'status': FoodPlaceStatus.approved,
        'isClosed': place.isClosed,
        'createdAt': place.createdAt != null
            ? Timestamp.fromDate(place.createdAt!)
            : FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Admin xác nhận & áp dụng báo cáo thay đổi địa chỉ / SĐT / đóng cửa của người dùng.
  static Future<void> applyReportAndResolve({
    required FoodPlaceReport report,
    required FoodEntertainmentPlace basePlace,
  }) async {
    var updated = basePlace.copyWith(status: FoodPlaceStatus.approved);

    if (report.reportType == FoodReportType.closed) {
      updated = updated.copyWith(isClosed: true);
    } else if (report.reportType == FoodReportType.changedAddress &&
        report.suggestedAddress.isNotEmpty) {
      updated = updated.copyWith(address: report.suggestedAddress);
    } else if (report.reportType == FoodReportType.changedPhone &&
        report.suggestedPhone.isNotEmpty) {
      updated = updated.copyWith(phone: report.suggestedPhone);
    } else {
      if (report.suggestedAddress.isNotEmpty) {
        updated = updated.copyWith(address: report.suggestedAddress);
      }
      if (report.suggestedPhone.isNotEmpty) {
        updated = updated.copyWith(phone: report.suggestedPhone);
      }
    }

    await upsertPlaceByAdmin(updated);
    await _reportsRef.doc(report.id).update({
      'status': 'resolved',
      'resolvedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> dismissReport(String reportId) {
    return _reportsRef.doc(reportId).update({
      'status': 'dismissed',
      'resolvedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> deleteReport(String reportId) {
    return _reportsRef.doc(reportId).delete();
  }

  static Future<void> deleteReview(String reviewId) {
    return _reviewsRef.doc(reviewId).delete();
  }
}
