import 'package:flutter/material.dart';

import '../../../../models/food_entertainment_place.dart';
import '../../../../models/ward_post.dart';
import '../../../../services/admin_auth_service.dart';
import '../../../../services/firestore_data_service.dart';
import '../../../../services/food_entertainment_service.dart';
import '../../../../services/ward_post_service.dart';
import 'admin_antt_screen.dart';
import 'admin_food_entertainment_screen.dart';
import 'admin_government_screen.dart';
import 'admin_hydrants_screen.dart';
import 'admin_posts_screen.dart';
import 'admin_quarters_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _seeding = false;

  Future<void> _seed() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Khởi tạo dữ liệu Firebase?'),
        content: const Text(
          'Chỉ dùng chức năng này một lần khi Firebase còn trống. '
          'Ứng dụng sẽ đưa dữ liệu trụ nước, khu phố, CSKV, cơ quan và ANTT hiện tại lên Firestore.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Khởi tạo'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _seeding = true);
    try {
      await FirestoreDataService.seedFromBundledAssets();
      _message('Đã khởi tạo dữ liệu Firebase thành công.');
    } catch (e) {
      _message('$e');
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  Future<void> _logout() async {
    await AdminAuthService.signOut();
    if (mounted) Navigator.of(context).pop();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản trị dữ liệu'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cloud_done_rounded, color: Color(0xFF1565C0)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Các thay đổi dưới đây được lưu lên Firebase và dùng chung cho các thiết bị đang cài ứng dụng.',
                    style: TextStyle(height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          StreamBuilder<List<WardPost>>(
            stream: WardPostService.watchAllPostsForAdmin(),
            builder: (context, snapshot) {
              final pendingCount = (snapshot.data ?? const <WardPost>[])
                  .where((p) => p.status == WardPostStatus.pending)
                  .length;
              return _AdminTile(
                icon: Icons.fact_check_rounded,
                title: 'Duyệt bài "Thông tin trong phường"',
                subtitle: pendingCount > 0
                    ? 'Đang có $pendingCount bài chờ duyệt'
                    : 'Duyệt, từ chối hoặc xóa bài đăng của người dân',
                badgeCount: pendingCount,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminPostsScreen()),
                ),
              );
            },
          ),
          StreamBuilder<List<FoodEntertainmentPlace>>(
            stream: FoodEntertainmentService.watchAllPlacesForAdmin(),
            builder: (context, placeSnap) {
              final pendingPlaces = (placeSnap.data ?? const [])
                  .where((p) => p.status == FoodPlaceStatus.pending)
                  .length;
              return StreamBuilder<List<FoodPlaceReport>>(
                stream: FoodEntertainmentService.watchReportsForAdmin(),
                builder: (context, reportSnap) {
                  final pendingReports = (reportSnap.data ?? const [])
                      .where((r) => r.status == 'pending')
                      .length;
                  final totalBadge = pendingPlaces + pendingReports;
                  return _AdminTile(
                    icon: Icons.store_mall_directory_rounded,
                    title: 'Danh bạ Tiện ích (Sức khỏe, Ăn uống, Mua sắm)',
                    subtitle: totalBadge > 0
                        ? '$pendingPlaces địa điểm chờ duyệt • $pendingReports báo cáo thay đổi'
                        : 'Duyệt địa điểm mới, xử lý báo cáo đóng cửa / đổi địa chỉ',
                    badgeCount: totalBadge,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminFoodEntertainmentScreen(),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          _AdminTile(
            icon: Icons.local_fire_department_rounded,
            title: 'Trụ nước PCCC',
            subtitle: 'Thêm, sửa, xóa trụ nước và thông tin liên quan',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminHydrantsScreen()),
            ),
          ),
          _AdminTile(
            icon: Icons.location_city_rounded,
            title: 'Khu phố & CSKV',
            subtitle: 'Sửa khu phố, thêm/xóa CSKV, cập nhật số điện thoại',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminQuartersScreen()),
            ),
          ),
          _AdminTile(
            icon: Icons.account_balance_rounded,
            title: 'Cơ quan nhà nước',
            subtitle: 'Tên, địa chỉ, SĐT, tọa độ và điểm chỉ đường',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminGovernmentScreen()),
            ),
          ),
          _AdminTile(
            icon: Icons.campaign_rounded,
            title: 'Phản ánh ANTT',
            subtitle: 'SĐT trực ban, địa chỉ và tọa độ chỉ đường',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminAnttScreen()),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _seeding ? null : _seed,
            icon: _seeding
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload_outlined),
            label: Text(
              _seeding
                  ? 'Đang khởi tạo dữ liệu...'
                  : 'Khởi tạo dữ liệu ban đầu lên Firebase',
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int badgeCount;
  final VoidCallback onTap;

  const _AdminTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badgeCount > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFD32F2F),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
