import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/food_entertainment_place.dart';
import '../../../../models/ward_info.dart';
import '../../../../services/firestore_data_service.dart';
import '../../../community/presentation/screens/ward_posts_screen.dart';
import '../../../cskv/presentation/screens/cskv_list_screen.dart';
import '../../../food_entertainment/presentation/screens/food_entertainment_screen.dart';
import '../../../government/presentation/screens/government_place_list_screen.dart';
import '../../../info/presentation/screens/information_screen.dart';
import '../../../info/presentation/screens/ward_intro_screen.dart';
import '../../../info/presentation/widgets/government_disclaimer_banner.dart';
import '../../../map/presentation/screens/hydrant_map_screen.dart';
import '../../../quarter/presentation/screens/quarter_list_screen.dart';
import '../../../quarter/presentation/screens/quarter_map_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 50,
        titleSpacing: 14,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Image.asset(
                'assets/images/logo_linh_xuan.png',
                width: 26,
                height: 26,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                WardInfoData.appDisplayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Bản đồ 18 khu phố',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const QuarterMapScreen()),
              );
            },
            icon: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const _GoogleMapsPinIcon(size: 22),
            ),
          ),
          IconButton(
            tooltip: 'Thông tin ứng dụng',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const InformationScreen()),
              );
            },
            icon: const Icon(Icons.info_outline_rounded, size: 24),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _NavGridButton(
                          icon: Icons.home_rounded,
                          label: 'Trang chủ',
                          color: const Color(0xFF1565C0),
                          selected: _selectedIndex == 0,
                          onTap: () => _selectTab(0),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _NavGridButton(
                          icon: Icons.local_hospital_rounded,
                          label: 'Sức khỏe -\nGiáo dục',
                          color: const Color(0xFF00897B),
                          selected: _selectedIndex == 1,
                          onTap: () => _selectTab(1),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _NavGridButton(
                          icon: Icons.restaurant_rounded,
                          label: 'Ăn uống -\nGiải trí',
                          color: const Color(0xFFE65100),
                          selected: _selectedIndex == 2,
                          onTap: () => _selectTab(2),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _NavGridButton(
                          icon: Icons.shopping_bag_rounded,
                          label: 'Mua sắm',
                          color: const Color(0xFFC2185B),
                          selected: _selectedIndex == 3,
                          onTap: () => _selectTab(3),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _NavGridButton(
                          icon: Icons.forum_rounded,
                          label: 'Thông tin trong phường',
                          color: const Color(0xFF6A1B9A),
                          selected: _selectedIndex == 4,
                          onTap: () => _selectTab(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                _HomeOverviewTab(
                  onOpenHealthEduTab: () => _selectTab(1),
                  onOpenFoodEntTab: () => _selectTab(2),
                  onOpenShoppingTab: () => _selectTab(3),
                  onOpenCommunityTab: () => _selectTab(4),
                ),
                const FoodEntertainmentScreen(
                  section: PlaceSection.healthEducation,
                  showAppBar: false,
                ),
                const FoodEntertainmentScreen(
                  section: PlaceSection.foodEntertainment,
                  showAppBar: false,
                ),
                const FoodEntertainmentScreen(
                  section: PlaceSection.shopping,
                  showAppBar: false,
                ),
                const WardPostsScreen(showAppBar: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavGridButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _NavGridButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color : color.withValues(alpha: 0.11),
      elevation: selected ? 2 : 0,
      shadowColor: color.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: selected ? color : color.withValues(alpha: 0.32),
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : color,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.8,
                    height: 1.18,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoogleMapsPinIcon extends StatelessWidget {
  final double size;

  const _GoogleMapsPinIcon({this.size = 22});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GoogleMapsPinPainter(),
    );
  }
}

class _GoogleMapsPinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.38);
    final radius = w * 0.34;

    // Tạo hình ghim Google Maps chuẩn để clip 4 mảng màu
    final pinPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..moveTo(center.dx - radius * 0.88, center.dy + radius * 0.45)
      ..quadraticBezierTo(
        center.dx - radius * 0.25,
        h * 0.78,
        center.dx,
        h * 0.96,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.25,
        h * 0.78,
        center.dx + radius * 0.88,
        center.dy + radius * 0.45,
      )
      ..close();

    canvas.save();
    canvas.clipPath(pinPath);

    // 1. Nền xanh lá phần dưới (Google Green #34A853)
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF34A853),
    );

    // 2. Mảng vàng góc trái giữa (Google Yellow #FBBC05)
    final yellowPath = Path()
      ..moveTo(0, h * 0.34)
      ..lineTo(w * 0.52, h * 0.54)
      ..lineTo(w * 0.36, h * 0.82)
      ..lineTo(0, h * 0.72)
      ..close();
    canvas.drawPath(yellowPath, Paint()..color = const Color(0xFFFBBC05));

    // 3. Mảng đỏ phía trên bên trái (Google Red #EA4335)
    final redPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.62, 0)
      ..lineTo(w * 0.38, h * 0.48)
      ..lineTo(0, h * 0.40)
      ..close();
    canvas.drawPath(redPath, Paint()..color = const Color(0xFFEA4335));

    // 4. Mảng xanh dương phía trên bên phải (Google Blue #4285F4)
    final bluePath = Path()
      ..moveTo(w * 0.50, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.56)
      ..lineTo(w * 0.38, h * 0.48)
      ..close();
    canvas.drawPath(bluePath, Paint()..color = const Color(0xFF4285F4));

    canvas.restore();

    // 5. Chấm tròn trắng ở giữa ghim
    canvas.drawCircle(
      center,
      radius * 0.44,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HomeOverviewTab extends StatefulWidget {
  final VoidCallback onOpenHealthEduTab;
  final VoidCallback onOpenFoodEntTab;
  final VoidCallback onOpenShoppingTab;
  final VoidCallback onOpenCommunityTab;

  const _HomeOverviewTab({
    required this.onOpenHealthEduTab,
    required this.onOpenFoodEntTab,
    required this.onOpenShoppingTab,
    required this.onOpenCommunityTab,
  });

  @override
  State<_HomeOverviewTab> createState() => _HomeOverviewTabState();
}

class _HomeOverviewTabState extends State<_HomeOverviewTab> {
  final TextEditingController _quickLookupController = TextEditingController();
  bool _introExpanded = false;
  bool _lookupExpanded = false;
  String _lookupQuery = '';

  @override
  void dispose() {
    _quickLookupController.dispose();
    super.dispose();
  }

  Future<void> _callDutyOfficer(BuildContext context, String phone) async {
    final opened = await launchUrl(
      Uri(scheme: 'tel', path: phone),
      mode: LaunchMode.externalApplication,
    );

    if (!opened && context.mounted) {
      _showMessage(context, 'Không thể mở trình gọi điện.');
    }
  }

  Future<void> _openDirections(
    BuildContext context,
    double latitude,
    double longitude,
  ) async {
    final appUri = Uri.parse('google.navigation:q=$latitude,$longitude');

    try {
      final opened = await launchUrl(
        appUri,
        mode: LaunchMode.externalApplication,
      );
      if (opened) return;
    } catch (_) {}

    final webUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
    );
    final opened = await launchUrl(
      webUri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && context.mounted) {
      _showMessage(context, 'Không thể mở Google Maps.');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showFeedbackSheet(BuildContext context) async {
    final settings = await FirestoreDataService.loadAnttSettings();
    if (!context.mounted) return;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Danh bạ trực ban ANTT công khai',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                settings.dutyTitle,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _FeedbackInfoRow(
                icon: Icons.location_on_outlined,
                text: settings.dutyAddress,
              ),
              const SizedBox(height: 8),
              _FeedbackInfoRow(
                icon: Icons.phone_outlined,
                text: settings.dutyPhone,
              ),
              const SizedBox(height: 10),
              const Text(
                'Lưu ý: Ứng dụng chỉ cung cấp số điện thoại trực ban công khai để người dân tự gọi trực tiếp qua nhà mạng; ứng dụng không đại diện cơ quan Công an và không tiếp nhận tin báo trực tuyến.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          _callDutyOfficer(context, settings.dutyPhone),
                      icon: const Icon(Icons.call_rounded),
                      label: const Text('Gọi trực ban'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openDirections(
                        context,
                        settings.latitude,
                        settings.longitude,
                      ),
                      icon: const Icon(Icons.directions_rounded),
                      label: const Text('Chỉ đường'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final parsedOld = WardInfoData.parseQuarterNumberQuery(_lookupQuery);
    final oldMatch =
        parsedOld == null ? null : WardInfoData.findByOldNumber(parsedOld);

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 22),
      children: [
        // Thanh tóm tắt ngắn gọn 1 dòng về Phường Linh Xuân
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 17,
                color: Color(0xFF1565C0),
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Phường Linh Xuân • ${WardInfoData.areaDisplay} • ${WardInfoData.populationDisplay} • 18 Khu phố',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.2,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D47A1),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Nhóm 1: Hành chính & Địa bàn 18 Khu phố (gộp tab Khu phố vào Trang chủ, dạng lưới 2 cột gọn)
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            'Hành chính & Địa bàn 18 Khu phố',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF374151),
            ),
          ),
        ),
        _TwoColumnTileGrid(
          tiles: [
            _CompactGridTile(
              icon: Icons.location_city_rounded,
              color: const Color(0xFF3949AB),
              title: '18 Khu phố',
              subtitle: 'Danh sách & nhân sự',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const QuarterListScreen(),
                  ),
                );
              },
            ),
            _CompactGridTile(
              icon: Icons.map_rounded,
              color: const Color(0xFF0288D1),
              title: 'Bản đồ 18 Khu phố',
              subtitle: 'Ranh giới Linh Xuân',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const QuarterMapScreen()),
                );
              },
            ),
            _CompactGridTile(
              icon: Icons.badge_rounded,
              color: const Color(0xFF2E7D32),
              title: 'Tra cứu CSKV',
              subtitle: 'Tìm & gọi nhanh',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CskvListScreen()),
                );
              },
            ),
            _CompactGridTile(
              icon: Icons.account_balance_rounded,
              color: const Color(0xFF1565C0),
              title: 'Cơ quan nhà nước',
              subtitle: 'UBND, Công an...',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const GovernmentPlaceListScreen(),
                  ),
                );
              },
            ),
            _CompactGridTile(
              icon: Icons.local_fire_department_rounded,
              color: const Color(0xFFE65100),
              title: 'Trụ nước PCCC',
              subtitle: 'Bản đồ chữa cháy',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HydrantMapScreen()),
                );
              },
            ),
            _CompactGridTile(
              icon: Icons.phone_in_talk_rounded,
              color: const Color(0xFFD32F2F),
              title: 'Trực ban ANTT',
              subtitle: 'Số gọi khẩn cấp',
              onTap: () => _showFeedbackSheet(context),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Nhóm 2: Tiện ích đời sống (lối tắt nhanh sang các tab chính)
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            'Tiện ích đời sống & Cộng đồng',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF374151),
            ),
          ),
        ),
        _TwoColumnTileGrid(
          tiles: [
            _CompactGridTile(
              icon: Icons.local_hospital_rounded,
              color: const Color(0xFF00897B),
              title: 'Sức khỏe - Giáo dục',
              subtitle: 'Bệnh viện, thuốc, trường',
              onTap: widget.onOpenHealthEduTab,
            ),
            _CompactGridTile(
              icon: Icons.restaurant_rounded,
              color: const Color(0xFFE65100),
              title: 'Ăn uống - Giải trí',
              subtitle: 'Quán ăn, cafe, karaoke',
              onTap: widget.onOpenFoodEntTab,
            ),
            _CompactGridTile(
              icon: Icons.shopping_bag_rounded,
              color: const Color(0xFFC2185B),
              title: 'Mua sắm',
              subtitle: 'Chợ, siêu thị, tạp hóa',
              onTap: widget.onOpenShoppingTab,
            ),
            _CompactGridTile(
              icon: Icons.forum_rounded,
              color: const Color(0xFF6A1B9A),
              title: 'Thông tin trong phường',
              subtitle: 'Phòng trọ, rao vặt...',
              onTap: widget.onOpenCommunityTab,
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Tab ngang thu gọn: Tra cứu khu phố cũ -> mới
        _ExpandableSlimTab(
          icon: Icons.swap_horiz_rounded,
          color: const Color(0xFF1976D2),
          title: 'Tra cứu khu phố cũ → mới (63 → 18)',
          subtitle: 'Nhập số khu phố cũ (1-63) để biết khu phố mới',
          expanded: _lookupExpanded,
          onToggle: () => setState(() => _lookupExpanded = !_lookupExpanded),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _quickLookupController,
                onChanged: (value) => setState(() => _lookupQuery = value),
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  hintText: 'Nhập số KP cũ (VD: 50, KP20...)',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _lookupQuery.trim().isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _quickLookupController.clear();
                            setState(() => _lookupQuery = '');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFFF5F7FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (parsedOld != null && oldMatch != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Khu phố $parsedOld cũ → ${oldMatch.newName} mới',
                        style: const TextStyle(
                          color: Color(0xFF1B5E20),
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        oldMatch.fullDescription,
                        style: const TextStyle(
                          color: Color(0xFF2E7D32),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => QuarterMapScreen(
                                initialQuarterNumber: oldMatch.newNumber,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.map_rounded, size: 17),
                        label: Text('Xem bản đồ ${oldMatch.newName}'),
                      ),
                    ],
                  ),
                ),
              ] else if (parsedOld != null &&
                  (parsedOld < 1 || parsedOld > 63)) ...[
                const SizedBox(height: 8),
                const Text(
                  'Vui lòng nhập số khu phố cũ từ 1 đến 63.',
                  style: TextStyle(color: Colors.redAccent, fontSize: 12.5),
                ),
              ],
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const WardIntroScreen(focusLookup: true),
                      ),
                    );
                  },
                  icon: const Icon(Icons.list_alt_rounded, size: 17),
                  label: const Text('Xem đủ 18 khu phố'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Tab ngang thu gọn: Giới thiệu Phường Linh Xuân
        _ExpandableSlimTab(
          icon: Icons.menu_book_rounded,
          color: const Color(0xFF00897B),
          title: 'Giới thiệu Phường Linh Xuân',
          subtitle: 'Thành lập 01/7/2025 • 63 → 18 khu phố • Trụ sở',
          expanded: _introExpanded,
          onToggle: () => setState(() => _introExpanded = !_introExpanded),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                WardInfoData.overviewParagraph1,
                style: TextStyle(fontSize: 13.8, height: 1.48),
              ),
              const SizedBox(height: 8),
              const Text(
                WardInfoData.overviewParagraph2,
                style: TextStyle(fontSize: 13.8, height: 1.48),
              ),
              const SizedBox(height: 8),
              const Text(
                'Trụ sở: ${WardInfoData.headquartersAddress}',
                style: TextStyle(
                  fontSize: 13.2,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1565C0),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const WardIntroScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 17),
                      label: const Text('Xem chi tiết 18 KP'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => _openDirections(
                      context,
                      WardInfoData.headquartersLatitude,
                      WardInfoData.headquartersLongitude,
                    ),
                    icon: const Icon(Icons.directions_rounded, size: 17),
                    label: const Text('Chỉ đường'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const GovernmentDisclaimerBanner(compact: true),
      ],
    );
  }
}

class _TwoColumnTileGrid extends StatelessWidget {
  final List<Widget> tiles;

  const _TwoColumnTileGrid({required this.tiles});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 8));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 8),
              Expanded(
                child: i + 1 < tiles.length
                    ? tiles[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _CompactGridTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _CompactGridTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.2,
                          height: 1.18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.2,
                          height: 1.2,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpandableSlimTab extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;

  const _ExpandableSlimTab({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.expanded,
    required this.onToggle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: expanded
              ? color.withValues(alpha: 0.35)
              : Colors.black.withValues(alpha: 0.06),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 19),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.8,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: color,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const Divider(height: 1, indent: 12, endIndent: 12),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: child,
            ),
          ],
        ],
      ),
    );
  }
}

class _FeedbackInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeedbackInfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.black54),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15, height: 1.35),
          ),
        ),
      ],
    );
  }
}
