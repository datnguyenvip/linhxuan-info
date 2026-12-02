import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/quarter.dart';
import '../../../../models/ward_info.dart';
import '../../../../services/quarter_service.dart';
import '../../../quarter/presentation/screens/quarter_detail_screen.dart';
import '../../../quarter/presentation/screens/quarter_map_screen.dart';
import '../widgets/government_disclaimer_banner.dart';

class WardIntroScreen extends StatefulWidget {
  final bool focusLookup;

  const WardIntroScreen({
    super.key,
    this.focusLookup = false,
  });

  @override
  State<WardIntroScreen> createState() => _WardIntroScreenState();
}

class _WardIntroScreenState extends State<WardIntroScreen> {
  final QuarterService _quarterService = QuarterService();
  final TextEditingController _lookupController = TextEditingController();
  final FocusNode _lookupFocusNode = FocusNode();
  final GlobalKey _lookupSectionKey = GlobalKey();

  Map<int, Quarter> _quarterByNumber = const {};
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadQuarters();
    if (widget.focusLookup) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final ctx = _lookupSectionKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
          );
        }
        _lookupFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _lookupController.dispose();
    _lookupFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadQuarters() async {
    try {
      final quarters = await _quarterService.loadQuarters();
      if (!mounted) return;
      final mapped = <int, Quarter>{};
      for (final q in quarters) {
        final match = RegExp(r'\d+').firstMatch('${q.id} ${q.name}');
        final number = int.tryParse(match?.group(0) ?? '');
        if (number != null) mapped[number] = q;
      }
      setState(() => _quarterByNumber = mapped);
    } catch (_) {
      // Vẫn hiển thị đầy đủ nội dung giới thiệu và bảng sáp nhập.
    }
  }

  void _openQuarter(QuarterMergerInfo merger) {
    final quarter = _quarterByNumber[merger.newNumber];
    if (quarter != null) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => QuarterDetailScreen(quarter: quarter)),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuarterMapScreen(
          initialQuarterNumber: merger.newNumber,
        ),
      ),
    );
  }

  Future<void> _openHeadquartersDirections() async {
    final appUri = Uri.parse(
      'google.navigation:q=${WardInfoData.headquartersLatitude},'
      '${WardInfoData.headquartersLongitude}',
    );
    try {
      final opened = await launchUrl(
        appUri,
        mode: LaunchMode.externalApplication,
      );
      if (opened) return;
    } catch (_) {}

    final webUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination='
      '${WardInfoData.headquartersLatitude},'
      '${WardInfoData.headquartersLongitude}',
    );
    final opened = await launchUrl(
      webUri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Không thể mở Google Maps.')),
        );
    }
  }

  List<QuarterMergerInfo> _filteredMergers() {
    final raw = _query.trim();
    if (raw.isEmpty) return WardInfoData.mergers;

    final parsedNum = WardInfoData.parseQuarterNumberQuery(raw);
    if (parsedNum != null) {
      final matches = <QuarterMergerInfo>[];
      final byNew = WardInfoData.findByNewNumber(parsedNum);
      final byOld = WardInfoData.findByOldNumber(parsedNum);
      if (byOld != null) matches.add(byOld);
      if (byNew != null && !matches.contains(byNew)) matches.add(byNew);
      if (matches.isNotEmpty) return matches;
    }

    final lower = raw.toLowerCase();
    return WardInfoData.mergers
        .where(
          (m) =>
              m.newName.toLowerCase().contains(lower) ||
              m.newId.toLowerCase().contains(lower) ||
              m.fullDescription.toLowerCase().contains(lower),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final parsedNumber = WardInfoData.parseQuarterNumberQuery(_query);
    final oldMatch =
        parsedNumber == null ? null : WardInfoData.findByOldNumber(parsedNumber);
    final filteredMergers = _filteredMergers();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giới thiệu Phường Linh Xuân'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Bản đồ 18 khu phố',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const QuarterMapScreen()),
              );
            },
            icon: const Icon(Icons.map_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          // Hero card tổng quan
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1976D2), Color(0xFF0D47A1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Image.asset(
                        'assets/images/logo_linh_xuan.png',
                        width: 48,
                        height: 48,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            WardInfoData.wardName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            WardInfoData.cityName,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _HeroMetricBadge(
                      icon: Icons.event_available_rounded,
                      label: 'Hoạt động: ${WardInfoData.establishedDate}',
                    ),
                    _HeroMetricBadge(
                      icon: Icons.square_foot_rounded,
                      label: 'Diện tích: ${WardInfoData.areaDisplay}',
                    ),
                    _HeroMetricBadge(
                      icon: Icons.groups_rounded,
                      label: 'Dân số: ${WardInfoData.populationDisplay}',
                    ),
                    _HeroMetricBadge(
                      icon: Icons.location_city_rounded,
                      label: '63 → 18 khu phố (7/2026)',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const GovernmentDisclaimerBanner(compact: true),
          const SizedBox(height: 14),

          // Thông tin thành lập
          const _WardCard(
            title: 'Tổng quan thành lập',
            icon: Icons.menu_book_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  WardInfoData.overviewParagraph1,
                  style: TextStyle(fontSize: 14.5, height: 1.55),
                ),
                SizedBox(height: 10),
                Text(
                  WardInfoData.overviewParagraph2,
                  style: TextStyle(fontSize: 14.5, height: 1.55),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Trung tâm chính trị, hành chính
          _WardCard(
            title: 'Trung tâm chính trị, hành chính',
            icon: Icons.account_balance_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: Color(0xFFD32F2F),
                      size: 21,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        WardInfoData.headquartersAddress,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _openHeadquartersDirections,
                        icon: const Icon(Icons.directions_rounded, size: 19),
                        label: const Text('Chỉ đường trụ sở'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const QuarterMapScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.map_outlined, size: 19),
                        label: const Text('Bản đồ 18 KP'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Tra cứu khu phố cũ -> mới
          _WardCard(
            key: _lookupSectionKey,
            title: 'Tra cứu khu phố cũ → mới (63 → 18)',
            icon: Icons.swap_horiz_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  WardInfoData.reorganizationIntro,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _lookupController,
                  focusNode: _lookupFocusNode,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Nhập số khu phố cũ (1-63) hoặc mới (1-18)...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF1976D2),
                    ),
                    suffixIcon: _query.trim().isNotEmpty
                        ? IconButton(
                            tooltip: 'Xóa tìm kiếm',
                            onPressed: () {
                              _lookupController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF4F6FA),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (parsedNumber != null && oldMatch != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF1976D2).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFF1565C0),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Khu phố $parsedNumber cũ → ${oldMatch.newName} mới',
                                style: const TextStyle(
                                  color: Color(0xFF0D47A1),
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          oldMatch.fullDescription,
                          style: const TextStyle(
                            color: Color(0xFF1565C0),
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          onPressed: () => _openQuarter(oldMatch),
                          icon: const Icon(Icons.map_rounded, size: 18),
                          label: Text(
                            'Xem bản đồ & thông tin ${oldMatch.newName}',
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (parsedNumber != null &&
                    (parsedNumber < 1 || parsedNumber > 63)) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Vui lòng nhập số khu phố cũ từ 1 đến 63.',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  _query.trim().isEmpty
                      ? 'Chi tiết 18 khu phố mới (chạm để xem bản đồ):'
                      : 'Kết quả lọc (${filteredMergers.length}/18 khu phố):',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 10),
                if (filteredMergers.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Không tìm thấy khu phố phù hợp.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  )
                else
                  ...filteredMergers.map((merger) {
                    return _MergerItemTile(
                      merger: merger,
                      highlightedOldNumber:
                          parsedNumber != null &&
                                  merger.oldNumbers.contains(parsedNumber)
                              ? parsedNumber
                              : null,
                      onTap: () => _openQuarter(merger),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetricBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroMetricBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _WardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _WardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1976D2), size: 22),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _MergerItemTile extends StatelessWidget {
  final QuarterMergerInfo merger;
  final int? highlightedOldNumber;
  final VoidCallback onTap;

  const _MergerItemTile({
    required this.merger,
    required this.highlightedOldNumber,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isHighlighted = highlightedOldNumber != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: isHighlighted
            ? const Color(0xFFE8F5E9)
            : const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFF1976D2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${merger.newNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            merger.newName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '(${merger.newId})',
                            style: const TextStyle(
                              color: Colors.black45,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        merger.fullDescription,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.4,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Icon(
                    Icons.map_outlined,
                    size: 20,
                    color: Color(0xFF1976D2),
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
