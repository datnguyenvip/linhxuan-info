import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config/app_config.dart';

/// Quản lý gợi ý đánh giá ứng dụng trong app (In-App Review) theo chuẩn
/// Apple App Store & Google Play (không chặn trải nghiệm, không review-gating).
class AppReviewService {
  AppReviewService._();

  static const String _keyPositiveActionCount = 'lx_review_positive_actions';
  static const String _keyLastPromptTimestampMs = 'lx_review_last_prompt_ms';

  /// Chỉ bắt đầu gợi ý sau tối thiểu 3 thao tác hữu ích thành công.
  static const int minPositiveActions = 3;

  /// Khoảng cách tối thiểu giữa 2 lần gọi hộp thoại đánh giá (90 ngày).
  static const Duration cooldown = Duration(days: 90);

  /// Ghi nhận một thao tác tra cứu / chỉ đường thành công của người dùng
  /// và gọi In-App Review khi đạt đủ ngưỡng + qua thời gian chờ.
  static Future<bool> recordPositiveAction({
    DateTime? now,
    Future<bool> Function()? isAvailableOverride,
    Future<void> Function()? requestReviewOverride,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final count = (prefs.getInt(_keyPositiveActionCount) ?? 0) + 1;
      await prefs.setInt(_keyPositiveActionCount, count);

      if (count < minPositiveActions) return false;

      final currentMs = (now ?? DateTime.now()).millisecondsSinceEpoch;
      final lastPromptMs = prefs.getInt(_keyLastPromptTimestampMs) ?? 0;
      if (lastPromptMs > 0 &&
          (currentMs - lastPromptMs) < cooldown.inMilliseconds) {
        return false;
      }

      final canRequest = isAvailableOverride != null
          ? await isAvailableOverride()
          : await InAppReview.instance.isAvailable();
      if (!canRequest) return false;

      await prefs.setInt(_keyLastPromptTimestampMs, currentMs);
      if (requestReviewOverride != null) {
        await requestReviewOverride();
      } else {
        await InAppReview.instance.requestReview();
      }
      return true;
    } catch (_) {
      // Bỏ qua lỗi nền tảng (ví dụ môi trường desktop/test) để không ảnh hưởng UX.
      return false;
    }
  }

  /// Mở trực tiếp trang đánh giá ứng dụng trên Google Play / Apple App Store.
  /// Dùng cho nút "Đánh giá ứng dụng" trong màn hình Thông tin.
  static Future<bool> openStoreReview() async {
    try {
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.macOS)) {
        await InAppReview.instance.openStoreListing(
          appStoreId: AppConfig.iosAppStoreId,
        );
        return true;
      }
    } catch (_) {
      // Fallback sang trình duyệt / store URL bên dưới.
    }

    final fallbackUrl = defaultTargetPlatform == TargetPlatform.iOS
        ? AppConfig.appStoreReviewUrl
        : AppConfig.googlePlayUrl;
    try {
      return await launchUrl(
        Uri.parse(fallbackUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
