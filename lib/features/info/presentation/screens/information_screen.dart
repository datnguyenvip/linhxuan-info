import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../models/ward_info.dart';
import '../../../admin/presentation/screens/admin_login_screen.dart';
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
                  Image.asset(
                    'assets/images/logo_linh_xuan.png',
                    width: 84,
                    height: 84,
                    fit: BoxFit.contain,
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
                ],
              ),
            ),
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
          const _InfoSection(
            title: 'Giới thiệu ứng dụng',
            children: [
              Text(
                'Linh Xuân Info được phát triển miễn phí nhằm hỗ trợ người dân và cán bộ '
                'tra cứu thông tin phường Linh Xuân, bản đồ 18 khu phố, chuyển đổi khu phố cũ → mới, '
                'CSKV, trụ nước PCCC, cơ quan nhà nước và bảng tin cộng đồng trong phường.',
                style: TextStyle(height: 1.5),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _InfoSection(
            title: 'Phát triển bởi',
            children: [
              Text(
                'Nguyễn Đắc Đạt',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 6),
              SelectableText('dodacnhadat2024@gmail.com'),
            ],
          ),
          const SizedBox(height: 12),
          const _InfoSection(
            title: 'Cam kết',
            children: [
              Text('• Miễn phí'),
              Text('• Không quảng cáo'),
              Text('• Không thu thập dữ liệu cá nhân'),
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
              '© 2026 Nguyễn Đắc Đạt',
              style: TextStyle(color: Colors.black45),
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
