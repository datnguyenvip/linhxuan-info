import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:path_provider/path_provider.dart';

import '../models/ward_post.dart';
import 'firestore_data_service.dart';

class ModerationState {
  final bool acceptedTerms;
  final Set<String> hiddenPostIds;
  final Set<String> blockedAuthorKeys;

  const ModerationState({
    this.acceptedTerms = false,
    this.hiddenPostIds = const {},
    this.blockedAuthorKeys = const {},
  });

  ModerationState copyWith({
    bool? acceptedTerms,
    Set<String>? hiddenPostIds,
    Set<String>? blockedAuthorKeys,
  }) {
    return ModerationState(
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      hiddenPostIds: hiddenPostIds ?? this.hiddenPostIds,
      blockedAuthorKeys: blockedAuthorKeys ?? this.blockedAuthorKeys,
    );
  }

  Map<String, dynamic> toJson() => {
    'acceptedTerms': acceptedTerms,
    'hiddenPostIds': hiddenPostIds.toList(growable: false),
    'blockedAuthorKeys': blockedAuthorKeys.toList(growable: false),
  };

  factory ModerationState.fromJson(Map<String, dynamic> json) {
    return ModerationState(
      acceptedTerms: json['acceptedTerms'] == true,
      hiddenPostIds: (json['hiddenPostIds'] is List)
          ? (json['hiddenPostIds'] as List)
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toSet()
          : const {},
      blockedAuthorKeys: (json['blockedAuthorKeys'] is List)
          ? (json['blockedAuthorKeys'] as List)
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toSet()
          : const {},
    );
  }
}

class WardPostModerationService {
  WardPostModerationService._();

  static const String reportsCollection = 'post_reports';
  static const List<String> reportReasons = [
    'Thông tin sai sự thật / Lừa đảo',
    'Nội dung phản cảm / Quấy rối / Xúc phạm',
    'Spam / Quảng cáo trái phép / Tín dụng đen',
    'Mạo danh cán bộ / cơ quan nhà nước',
    'Tự ý đăng SĐT / thông tin cá nhân cần gỡ bỏ',
    'Lý do khác',
  ];

  static ModerationState _memoryState = const ModerationState();
  static bool _loadedFromDisk = false;

  static String authorKeyForPost(WardPost post) {
    final phone = post.contactPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    final name = post.authorName.trim().toLowerCase();
    if (phone.isNotEmpty) return 'phone:$phone|$name';
    return 'author:$name';
  }

  static bool isVisible(WardPost post, ModerationState state) {
    if (state.hiddenPostIds.contains(post.id)) return false;
    final key = authorKeyForPost(post);
    if (state.blockedAuthorKeys.contains(key)) return false;
    return true;
  }

  static Future<File?> _resolveStateFile() async {
    try {
      final dir = await getApplicationSupportDirectory();
      return File('${dir.path}/ugc_moderation_state.json');
    } catch (_) {
      return null;
    }
  }

  static Future<ModerationState> loadState() async {
    if (_loadedFromDisk) return _memoryState;
    final file = await _resolveStateFile();
    if (file != null) {
      try {
        if (await file.exists()) {
          final raw = await file.readAsString();
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            _memoryState = ModerationState.fromJson(decoded);
          }
        }
      } catch (_) {}
    }
    _loadedFromDisk = true;
    return _memoryState;
  }

  static Future<void> _saveState(ModerationState next) async {
    _memoryState = next;
    _loadedFromDisk = true;
    final file = await _resolveStateFile();
    if (file != null) {
      try {
        await file.parent.create(recursive: true);
        await file.writeAsString(jsonEncode(next.toJson()));
      } catch (_) {}
    }
  }

  static Future<ModerationState> setAcceptedTerms(bool accepted) async {
    final current = await loadState();
    final next = current.copyWith(acceptedTerms: accepted);
    await _saveState(next);
    return next;
  }

  static Future<ModerationState> hidePost(String postId) async {
    final current = await loadState();
    final nextIds = {...current.hiddenPostIds, postId};
    final next = current.copyWith(hiddenPostIds: nextIds);
    await _saveState(next);
    return next;
  }

  static Future<ModerationState> blockAuthor(WardPost post) async {
    final current = await loadState();
    final nextAuthors = {
      ...current.blockedAuthorKeys,
      authorKeyForPost(post),
    };
    final nextIds = {...current.hiddenPostIds, post.id};
    final next = current.copyWith(
      hiddenPostIds: nextIds,
      blockedAuthorKeys: nextAuthors,
    );
    await _saveState(next);
    return next;
  }

  static Future<ModerationState> clearHiddenAndBlocked() async {
    final current = await loadState();
    final next = current.copyWith(
      hiddenPostIds: const {},
      blockedAuthorKeys: const {},
    );
    await _saveState(next);
    return next;
  }

  static Future<ModerationState> reportPost({
    required WardPost post,
    required String reason,
    String details = '',
  }) async {
    // Ẩn ngay bài viết bị báo cáo trên thiết bị người dùng theo yêu cầu Google Play UGC.
    final nextState = await hidePost(post.id);

    // Gửi báo cáo lên Cloud Firestore (nếu có mạng và rules đã cập nhật).
    try {
      await FirestoreDataService.db.collection(reportsCollection).add({
        'postId': post.id,
        'postAuthor': post.authorName,
        'postCategory': post.category,
        'reason': reason.trim(),
        'details': details.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Vẫn đảm bảo trải nghiệm báo cáo & ẩn bài không bị gián đoạn.
    }

    return nextState;
  }

  static String authorKeyForReviewName(String reviewerName) {
    final normalized = reviewerName.trim().toLowerCase();
    return 'reviewer:${normalized.isEmpty ? 'nguoi dan linh xuan' : normalized}';
  }

  static bool isReviewVisible({
    required String reviewId,
    required String reviewerName,
    required ModerationState state,
  }) {
    if (state.hiddenPostIds.contains('rev:$reviewId')) return false;
    if (state.blockedAuthorKeys.contains(authorKeyForReviewName(reviewerName))) {
      return false;
    }
    return true;
  }

  static Future<ModerationState> hideReview(String reviewId) async {
    final current = await loadState();
    final next = current.copyWith(
      hiddenPostIds: {...current.hiddenPostIds, 'rev:$reviewId'},
    );
    await _saveState(next);
    return next;
  }

  static Future<ModerationState> blockReviewer({
    required String reviewId,
    required String reviewerName,
  }) async {
    final current = await loadState();
    final next = current.copyWith(
      hiddenPostIds: {...current.hiddenPostIds, 'rev:$reviewId'},
      blockedAuthorKeys: {
        ...current.blockedAuthorKeys,
        authorKeyForReviewName(reviewerName),
      },
    );
    await _saveState(next);
    return next;
  }

  static Future<ModerationState> reportReview({
    required String reviewId,
    required String placeId,
    required String placeName,
    required String reviewerName,
    required String reason,
  }) async {
    final nextState = await hideReview(reviewId);
    try {
      final rawDetails =
          '[Báo cáo đánh giá vi phạm - ID:$reviewId - Người gửi:${reviewerName.isEmpty ? "Ẩn danh" : reviewerName}] $reason';
      final safeDetails = rawDetails.length > 480
          ? rawDetails.substring(0, 480)
          : rawDetails;
      await FirestoreDataService.db.collection('food_reports').add({
        'placeId': placeId,
        'placeName': placeName.trim(),
        'reportType': 'other',
        'suggestedAddress': '',
        'suggestedPhone': '',
        'details': safeDetails,
        'reporterName': 'Báo cáo UGC',
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
    return nextState;
  }
}
