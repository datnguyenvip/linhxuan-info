import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/config/app_config.dart';
import '../../../../models/ward_info.dart';
import '../../../../services/app_review_service.dart';
import '../../../admin/presentation/screens/admin_login_screen.dart';
import '../widgets/government_disclaimer_banner.dart';
import 'legal_policies_screen.dart';
import 'ward_intro_screen.dart';

class InformationScreen extends StatelessWidget {
  final bool showAppBar;

  const InformationScreen({super.key, this.showAppBar = true});

  void _openAdmin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
    );
  }

  void _openWardIntro(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WardIntroScreen()),
    );
  }

  void _openLegal(BuildContext context, LegalSection section) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LegalPoliciesScreen(initialSection: section),
      ),
    );
  }

  Future<void> _rateApp(BuildContext context) async {
    final opened = await AppReviewService.openStoreReview();
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Không thể mở kho ứng dụng lúc này. Vui lòng thử lại sau.'),
          ),
        );
    }
  }

  Future<void> _shareApp(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    await SharePlus.instance.share(
      ShareParams(
        subject: 'Linh Xuân Info — Bản đồ 18 Khu phố & 4.000+ Tiện ích',
        text:
            'Mời bạn dùng thử ứng dụng Linh Xuân Info (miễn phí, không quảng cáo): '
            'tra cứu đổi 63 → 18 khu phố mới, 4.000+ quán ăn & tiện ích quanh 5 km, '
            'danh bạ CSKV và phòng trọ – việc làm tại Phường Linh Xuân.\n'
            'Tải ngay (Android & iOS): ${AppConfig.smartDownloadUrl}',
        sharePositionOrigin: origin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/logo_linh_xuan.png',
                    width: 84,
                    height: 84,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  WardInfoData.appDisplayName,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Phiên bản ${AppConfig.version}',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 6),
                const Text(
                  AppConfig.slogan,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const GovernmentDisclaimerBanner(),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 10,
            ),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE8EAF6),
              child: Icon(
                Icons.menu_book_rounded,
                color: Color(0xFF3949AB),
              ),
            ),
            title: const Text(
              'Giới thiệu Phường Linh Xuân',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Diện tích 12,29 km² • 158.334 người • Sắp xếp 63 → 18 khu phố',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _openWardIntro(context),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          child: Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF3E0),
                  child: Icon(
                    Icons.gavel_rounded,
                    color: Color(0xFFE65100),
                  ),
                ),
                title: const Text(
                  'Miễn trừ trách nhiệm & Nguồn (.gov.vn)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Ứng dụng độc lập, không đại diện cơ quan nhà nước & nguồn tham khảo',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _openLegal(context, LegalSection.disclaimer),
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE3F2FD),
                  child: Icon(
                    Icons.privacy_tip_rounded,
                    color: Color(0xFF1565C0),
                  ),
                ),
                title: const Text(
                  'Chính sách quyền riêng tư & Xóa dữ liệu',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Minh bạch dữ liệu bảng tin cộng đồng & quyền yêu cầu gỡ bỏ thông tin',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _openLegal(context, LegalSection.privacy),
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(
                    Icons.verified_user_rounded,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                title: const Text(
                  'Điều khoản sử dụng & Quy tắc cộng đồng',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Quy định đăng tin, kiểm duyệt, báo cáo vi phạm và chặn người đăng',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _openLegal(context, LegalSection.ugcTerms),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          child: Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF8E1),
                  child: Icon(
                    Icons.star_rate_rounded,
                    color: Color(0xFFF59E0B),
                  ),
                ),
                title: const Text(
                  'Đánh giá ứng dụng',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Ủng hộ Linh Xuân Info bằng một đánh giá trên Google Play / App Store',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _rateApp(context),
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE0F7FA),
                  child: Icon(
                    Icons.share_rounded,
                    color: Color(0xFF00838F),
                  ),
                ),
                title: const Text(
                  'Chia sẻ Linh Xuân Info',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Gửi link tải chung (Android & iOS) cho người thân, hàng xóm',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _shareApp(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _InfoSection(
          title: 'Giới thiệu ứng dụng',
          children: [
            Text(
              'Linh Xuân Info là tiện ích cộng đồng độc lập được phát triển miễn phí nhằm hỗ trợ người dân '
              'tra cứu thông tin tham khảo địa bàn phường Linh Xuân, bản đồ 18 khu phố, chuyển đổi khu phố cũ → mới, '
              'danh bạ công khai (CSKV, cơ quan hành chính), trụ nước PCCC và bảng tin rao vặt cộng đồng có kiểm duyệt.',
              style: TextStyle(height: 1.5),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _InfoSection(
          title: 'Nhà phát triển độc lập',
          children: [
            Text(
              AppConfig.developerName,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 6),
            SelectableText(AppConfig.supportEmail),
          ],
        ),
        const SizedBox(height: 12),
        const _InfoSection(
          title: 'Cam kết minh bạch',
          children: [
            Text('• Hoàn toàn miễn phí, không chứa quảng cáo'),
            SizedBox(height: 4),
            Text('• Tra cứu bản đồ & danh bạ không cần tạo tài khoản'),
            SizedBox(height: 4),
            Text(
              '• Chỉ lưu nội dung/SĐT/ảnh khi người dùng chủ động gửi lên Bảng tin cộng đồng và hỗ trợ gỡ bỏ bất cứ lúc nào',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 10,
            ),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE3F2FD),
              child: Icon(
                Icons.admin_panel_settings_rounded,
                color: Color(0xFF1565C0),
              ),
            ),
            title: const Text(
              'Quản trị viên',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Đăng nhập bằng mật khẩu để duyệt bài đăng & chỉnh sửa dữ liệu',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _openAdmin(context),
          ),
        ),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            '© 2026 ${AppConfig.developerName} • Ứng dụng cộng đồng độc lập',
            style: TextStyle(color: Colors.black45, fontSize: 12.5),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );

    if (!showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: const Text('Thông tin'), centerTitle: true),
      body: body,
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }
}
