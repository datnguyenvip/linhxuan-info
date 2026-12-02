import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/ward_info.dart';
import '../../../../services/firestore_data_service.dart';
import '../../../community/presentation/screens/ward_posts_screen.dart';
import '../../../cskv/presentation/screens/cskv_list_screen.dart';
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

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_tabController.index == index) return;
    _tabController.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 52,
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
            icon: const Icon(Icons.map_rounded, size: 22),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(42),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelPadding: const EdgeInsets.symmetric(horizontal: 14),
            labelStyle: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
            tabs: const [
              Tab(height: 40, text: 'Trang chủ'),
              Tab(height: 40, text: 'Khu phố'),
              Tab(height: 40, text: 'Thông tin trong phường'),
              Tab(height: 40, text: 'Thông tin'),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _HomeOverviewTab(
            onOpenQuarterTab: () => _selectTab(1),
            onOpenCommunityTab: () => _selectTab(2),
          ),
          const QuarterListScreen(showAppBar: false),
          const WardPostsScreen(showAppBar: false),
          const InformationScreen(showAppBar: false),
        ],
      ),
    );
  }
}

class _HomeOverviewTab extends StatefulWidget {
  final VoidCallback onOpenQuarterTab;
  final VoidCallback onOpenCommunityTab;

  const _HomeOverviewTab({
    required this.onOpenQuarterTab,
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
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      children: [
        // Thanh tóm tắt ngắn gọn 1 dòng về Phường Linh Xuân
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 18,
                color: Color(0xFF1565C0),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Phường Linh Xuân • ${WardInfoData.areaDisplay} • ${WardInfoData.populationDisplay} • 18 KP',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.8,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D47A1),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Tab ngang nhỏ bấm vào bung nội dung: Giới thiệu Phường Linh Xuân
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
        const SizedBox(height: 8),

        // Tab ngang nhỏ bấm vào bung nội dung: Tra cứu khu phố cũ -> mới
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

        // Các thanh tab ngang nhỏ gọn cho từng chức năng chính
        _SlimActionTab(
          icon: Icons.forum_rounded,
          color: const Color(0xFF1976D2),
          title: 'Thông tin trong phường',
          subtitle: 'Đăng & xem tin phòng trọ, bán nhà, rao vặt',
          onTap: widget.onOpenCommunityTab,
        ),
        const SizedBox(height: 8),
        _SlimActionTab(
          icon: Icons.location_city_rounded,
          color: const Color(0xFF3949AB),
          title: 'Danh sách 18 Khu phố',
          subtitle: 'Chạm từng khu phố để xem bản đồ & nhân sự',
          onTap: widget.onOpenQuarterTab,
        ),
        const SizedBox(height: 8),
        _SlimActionTab(
          icon: Icons.map_rounded,
          color: const Color(0xFF0288D1),
          title: 'Bản đồ 18 Khu phố',
          subtitle: 'Xem toàn bộ ranh giới 18 khu phố Linh Xuân',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const QuarterMapScreen()),
            );
          },
        ),
        const SizedBox(height: 8),
        _SlimActionTab(
          icon: Icons.badge_rounded,
          color: const Color(0xFF2E7D32),
          title: 'Tra cứu CSKV',
          subtitle: 'Tìm tên, khu phố phụ trách & gọi nhanh',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CskvListScreen()),
            );
          },
        ),
        const SizedBox(height: 8),
        _SlimActionTab(
          icon: Icons.account_balance_rounded,
          color: const Color(0xFF1565C0),
          title: 'Cơ quan nhà nước',
          subtitle: 'UBND phường, Công an phường & chỉ đường',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const GovernmentPlaceListScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        _SlimActionTab(
          icon: Icons.local_fire_department_rounded,
          color: const Color(0xFFE65100),
          title: 'Trụ nước PCCC',
          subtitle: 'Bản đồ & vị trí trụ nước chữa cháy',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HydrantMapScreen()),
            );
          },
        ),
        const SizedBox(height: 8),
        _SlimActionTab(
          icon: Icons.phone_in_talk_rounded,
          color: const Color(0xFFD32F2F),
          title: 'Danh bạ trực ban ANTT',
          subtitle: 'Số điện thoại trực ban công khai & chỉ đường',
          onTap: () => _showFeedbackSheet(context),
        ),
        const SizedBox(height: 12),
        const GovernmentDisclaimerBanner(compact: true),
      ],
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: expanded
              ? color.withValues(alpha: 0.35)
              : Colors.black.withValues(alpha: 0.06),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, color: color, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.2,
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
            const Divider(height: 1, indent: 14, endIndent: 14),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: child,
            ),
          ],
        ],
      ),
    );
  }
}

class _SlimActionTab extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SlimActionTab({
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
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0C000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: color, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.2,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.black38,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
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
