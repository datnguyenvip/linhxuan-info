import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ward_post.dart';
import 'firestore_data_service.dart';

class WardPostService {
  WardPostService._();

  static const String collection = 'ward_posts';
  static const int maxImagesPerPost = 3;
  static const int maxSingleImageBase64Length = 300000;
  static const int maxTotalImagesBase64Length = 750000;

  static const List<String> _prohibitedTerms = [
    'cờ bạc',
    'cá độ',
    'tín dụng đen',
    'bốc bát họ',
    'vay nóng',
    'đồi trụy',
    'khiêu dâm',
    'mại dâm',
    'ma túy',
    'vũ khí',
  ];

  static bool containsProhibitedContent(String raw) {
    final lower = raw.toLowerCase();
    return _prohibitedTerms.any(lower.contains);
  }

  static CollectionReference<Map<String, dynamic>> get _ref =>
      FirestoreDataService.db.collection(collection);

  static Stream<List<WardPost>> watchApprovedPosts() {
    return _ref
        .where('status', isEqualTo: WardPostStatus.approved)
        .snapshots()
        .map((snapshot) {
          final posts = snapshot.docs
              .map((doc) => WardPost.fromMap(doc.id, doc.data()))
              .toList();
          posts.sort(_sortNewestFirst);
          return posts;
        });
  }

  static Stream<List<WardPost>> watchAllPostsForAdmin() {
    return _ref.snapshots().map((snapshot) {
      final posts = snapshot.docs
          .map((doc) => WardPost.fromMap(doc.id, doc.data()))
          .toList();
      posts.sort(_sortNewestFirst);
      return posts;
    });
  }

  static Future<void> submitPost({
    required String category,
    required String content,
    required String quarter,
    required String contactPhone,
    required String authorName,
    required List<String> imagesBase64,
  }) async {
    final trimmedContent = content.trim();
    if (trimmedContent.length < 5) {
      throw ArgumentError('Nội dung bài đăng cần ít nhất 5 ký tự.');
    }
    if (trimmedContent.length > 2000) {
      throw ArgumentError('Nội dung bài đăng không được vượt quá 2000 ký tự.');
    }
    if (containsProhibitedContent('$trimmedContent $authorName')) {
      throw ArgumentError(
        'Nội dung có từ ngữ vi phạm Quy tắc cộng đồng. Vui lòng kiểm tra lại.',
      );
    }
    if (imagesBase64.length > maxImagesPerPost) {
      throw ArgumentError('Chỉ có thể đính kèm tối đa $maxImagesPerPost ảnh.');
    }

    var totalSize = 0;
    for (final img in imagesBase64) {
      if (img.length > maxSingleImageBase64Length) {
        throw ArgumentError(
          'Có hình ảnh dung lượng quá lớn. Vui lòng chọn ảnh nhỏ hơn.',
        );
      }
      totalSize += img.length;
    }
    if (totalSize > maxTotalImagesBase64Length) {
      throw ArgumentError(
        'Tổng dung lượng ảnh đính kèm quá lớn. Vui lòng giảm số lượng ảnh.',
      );
    }

    await _ref.add({
      'category': category.trim().isEmpty
          ? WardPostCategories.all.last
          : category.trim(),
      'content': trimmedContent,
      'quarter': quarter.trim(),
      'contactPhone': contactPhone.trim(),
      'authorName': authorName.trim().isEmpty
          ? 'Người dân Linh Xuân'
          : authorName.trim(),
      'imagesBase64': imagesBase64,
      'status': WardPostStatus.pending,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> approvePost(String postId) {
    return _ref.doc(postId).update({
      'status': WardPostStatus.approved,
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewNote': '',
    });
  }

  static Future<void> rejectPost(String postId, {String note = ''}) {
    return _ref.doc(postId).update({
      'status': WardPostStatus.rejected,
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewNote': note.trim(),
    });
  }

  static Future<void> deletePost(String postId) {
    return _ref.doc(postId).delete();
  }

  static int _sortNewestFirst(WardPost a, WardPost b) {
    final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
    final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
    return bTime.compareTo(aTime);
  }
}
