import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/app_config.dart';

enum LegalSection { disclaimer, privacy, ugcTerms }

class LegalPoliciesScreen extends StatefulWidget {
  final LegalSection initialSection;

  const LegalPoliciesScreen({
    super.key,
    this.initialSection = LegalSection.disclaimer,
  });

  @override
  State<LegalPoliciesScreen> createState() => _LegalPoliciesScreenState();
}

class _LegalPoliciesScreenState extends State<LegalPoliciesScreen> {
  final GlobalKey _disclaimerKey = GlobalKey();
  final GlobalKey _privacyKey = GlobalKey();
  final GlobalKey _ugcKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.initialSection != LegalSection.disclaimer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final targetKey = switch (widget.initialSection) {
          LegalSection.disclaimer => _disclaimerKey,
          LegalSection.privacy => _privacyKey,
          LegalSection.ugcTerms => _ugcKey,
        };
        final ctx = targetKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _openUrl(String url) async {
    try {
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        _showMessage('Không thể mở trình duyệt cho liên kết: $url');
      }
    } catch (_) {
      _showMessage('Không thể mở liên kết: $url');
    }
  }

  Future<void> _sendDataDeletionRequest() async {
    final mailUri = Uri(
      scheme: 'mailto',
      path: AppConfig.supportEmail,
      queryParameters: {
        'subject': '[Linh Xuân Info] Yêu cầu xóa dữ liệu / bài đăng',
        'body':
            'Xin chào Quản trị viên,\n\nTôi muốn yêu cầu gỡ bỏ bài đăng / số điện thoại / hình ảnh đã gửi trên ứng dụng Linh Xuân Info.\n- Tên người đăng / SĐT cần gỡ:\n- Nội dung bài đăng:\n\nXin cảm ơn.',
      },
    );
    try {
      final opened = await launchUrl(mailUri);
      if (!opened && mounted) {
        _showMessage(
          'Vui lòng gửi email trực tiếp tới ${AppConfig.supportEmail}',
        );
      }
    } catch (_) {
      _showMessage(
        'Vui lòng gửi email trực tiếp tới ${AppConfig.supportEmail}',
      );
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Miễn trừ & Chính sách bảo mật'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          // 1. Tuyên bố miễn trừ trách nhiệm & Nguồn thông tin chính phủ
          _PolicyCard(
            key: _disclaimerKey,
            icon: Icons.gavel_rounded,
            iconColor: const Color(0xFFD84315),
            title: '1. Tuyên bố miễn trừ trách nhiệm (Không đại diện cơ quan nhà nước)',
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFFFB300).withValues(alpha: 0.5),
                  ),
                ),
                child: const Text(
                  AppConfig.nonAffiliationFull,
                  style: TextStyle(
                    fontSize: 14.2,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4E342E),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Nguồn thông tin tham khảo chính thức (.gov.vn):',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...AppConfig.officialSources.map(
                (source) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F8FC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.06),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        source.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        source.description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => _openUrl(source.url),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.open_in_new_rounded,
                                size: 16,
                                color: Color(0xFF1565C0),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  source.url,
                                  style: const TextStyle(
                                    color: Color(0xFF1565C0),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Text(
                'Lưu ý: Các tính năng gọi điện (CSKV, trực ban) hoặc chỉ đường chỉ mở ứng dụng Điện thoại / Bản đồ mặc định trên thiết bị của người dùng theo số điện thoại công khai, ứng dụng không tiếp nhận hay giải quyết thủ tục hành chính, tin báo tố giác thay cơ quan chức năng.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  height: 1.45,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 2. Chính sách quyền riêng tư & An toàn dữ liệu
          _PolicyCard(
            key: _privacyKey,
            icon: Icons.privacy_tip_rounded,
            iconColor: const Color(0xFF1565C0),
            title: '2. Chính sách quyền riêng tư & An toàn dữ liệu',
            children: [
              const _BulletPoint(
                title: 'Tra cứu không cần đăng ký tài khoản:',
                body:
                    'Người dùng có thể tra cứu bản đồ 18 khu phố, chuyển đổi khu phố cũ → mới, trụ nước PCCC và danh bạ công khai mà không cần tạo tài khoản hay cung cấp thông tin cá nhân.',
              ),
              const _BulletPoint(
                title: 'Dữ liệu do người dùng chủ động gửi (Bảng tin & Đánh giá địa điểm):',
                body:
                    'Khi bạn tự nguyện gửi bài tại mục "Thông tin trong phường" hoặc gửi đánh giá, đề xuất, báo cáo cập nhật địa điểm trong 3 danh bạ tiện ích, ứng dụng sẽ thu thập nội dung bạn nhập gồm: Nội dung bài viết/nhận xét, Tên hiển thị (tùy chọn), Số điện thoại liên hệ (tùy chọn) và Hình ảnh đính kèm (tùy chọn trên bảng tin). Các dữ liệu này được truyền qua kết nối mã hóa HTTPS tới Google Cloud Firestore.',
              ),
              const _BulletPoint(
                title: 'Quyền truy cập Thiết bị (Máy ảnh & Thư viện ảnh):',
                body:
                    'Ứng dụng chỉ truy cập ảnh bạn chọn thông qua trình chọn ảnh hệ thống khi bạn bấm nút đính kèm/chụp ảnh cho bài đăng. Ứng dụng không tự động quét kho ảnh, không thu thập danh bạ, không theo dõi vị trí nền (GPS), không chứa quảng cáo và không bán hay chia sẻ dữ liệu cho bên thứ ba vì mục đích tiếp thị.',
              ),
              const _BulletPoint(
                title: 'Lưu trữ cục bộ trên thiết bị:',
                body:
                    'Danh sách bài viết/đánh giá bạn đã ẩn hoặc người dùng bạn đã chặn được lưu cục bộ ngay trên thiết bị của bạn để lọc nội dung.',
              ),
              const _BulletPoint(
                title: 'Quyền yêu cầu xóa dữ liệu cá nhân / gỡ bài đăng:',
                body:
                    'Bạn có thể yêu cầu gỡ bỏ ngay lập tức bài đăng, đánh giá, hình ảnh hoặc số điện thoại liên hệ đã gửi bất cứ lúc nào bằng nút "Báo cáo / Yêu cầu gỡ" ngay trên nội dung hoặc gửi email trực tiếp cho Quản trị viên.',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: _sendDataDeletionRequest,
                    icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                    label: const Text('Yêu cầu xóa bài đăng / dữ liệu'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _openUrl(AppConfig.privacyPolicyUrl),
                    icon: const Icon(Icons.open_in_new_rounded, size: 17),
                    label: const Text('Mở trang Chính sách bảo mật (Web)'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 3. Điều khoản sử dụng & Quy tắc nội dung cộng đồng (UGC)
          _PolicyCard(
            key: _ugcKey,
            icon: Icons.verified_user_rounded,
            iconColor: const Color(0xFF2E7D32),
            title: '3. Điều khoản sử dụng & Quy tắc cộng đồng (UGC)',
            children: const [
              _BulletPoint(
                title: 'Nghiêm cấm nội dung vi phạm:',
                body:
                    'Người dùng cam kết KHÔNG đăng tải thông tin sai sự thật, lừa đảo, tín dụng đen, cờ bạc, hàng cấm, nội dung khiêu dâm/phản cảm, ngôn từ thù ghét, quấy rối, xúc phạm cá nhân/tổ chức, mạo danh cán bộ/cơ quan nhà nước hoặc công khai số điện thoại của người khác khi chưa được phép.',
              ),
              _BulletPoint(
                title: 'Cơ chế kiểm duyệt trước khi hiển thị:',
                body:
                    'Mọi bài đăng từ cộng đồng đều ở trạng thái chờ duyệt và chỉ hiển thị sau khi được Quản trị viên kiểm tra.',
              ),
              _BulletPoint(
                title: 'Báo cáo vi phạm & Chặn người đăng:',
                body:
                    'Trên mỗi bài đăng công khai đều có menu (⋮) cho phép người dùng "Báo cáo vi phạm", "Ẩn bài viết" hoặc "Chặn người đăng". Bài bị báo cáo/ẩn sẽ biến mất ngay lập tức khỏi thiết bị của bạn và Quản trị viên cam kết xem xét, gỡ bỏ nội dung vi phạm trong vòng tối đa 24 giờ.',
              ),
              _BulletPoint(
                title: 'Liên hệ hỗ trợ & khiếu nại:',
                body:
                    'Nhà phát triển: ${AppConfig.developerName} • Email: ${AppConfig.supportEmail}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final List<Widget> children;

  const _PolicyCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String title;
  final String body;

  const _BulletPoint({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• $title',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14.2,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              body,
              style: const TextStyle(
                fontSize: 13.8,
                height: 1.48,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
