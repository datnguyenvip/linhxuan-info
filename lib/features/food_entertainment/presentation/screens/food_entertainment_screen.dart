import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/food_entertainment_place.dart';
import '../../../../services/app_review_service.dart';
import '../../../../services/food_entertainment_service.dart';
import '../../../../services/ward_post_moderation_service.dart';
import '../../../info/presentation/screens/legal_policies_screen.dart';

enum _ReviewMenuAction { report, hide, blockAuthor }

enum _AreaFilter {
  all('Tất cả (≤ 5km)'),
  inWard('Trong P. Linh Xuân'),
  nearby('Lân cận ≤ 5km');

  final String label;
  const _AreaFilter(this.label);
}

class FoodEntertainmentScreen extends StatefulWidget {
  final PlaceSection section;
  final bool showAppBar;

  const FoodEntertainmentScreen({
    super.key,
    this.section = PlaceSection.foodEntertainment,
    this.showAppBar = true,
  });

  @override
  State<FoodEntertainmentScreen> createState() =>
      _FoodEntertainmentScreenState();
}

class _FoodEntertainmentScreenState extends State<FoodEntertainmentScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Map<String, String> _searchCache = {};
  late Future<List<FoodEntertainmentPlace>> _future;

  FoodEntertainmentCategory? _selectedCategory;
  _AreaFilter _areaFilter = _AreaFilter.all;
  String _query = '';
  ModerationState _moderationState = const ModerationState();

  @override
  void initState() {
    super.initState();
    _future = FoodEntertainmentService.loadPublicPlaces(section: widget.section);
    _loadModerationState();
  }

  Future<void> _loadModerationState() async {
    final loaded = await WardPostModerationService.loadState();
    if (!mounted) return;
    setState(() => _moderationState = loaded);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = FoodEntertainmentService.loadPublicPlaces(
        section: widget.section,
      );
    });
    await _future;
  }

  String _normalize(String input) {
    const withDiacritics =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
    const withoutDiacritics =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
        'AAAAAAAAAAAAAAAAAEEEEEEEEEEEIIIIIOOOOOOOOOOOOOOOOOUUUUUUUUUUUYYYYYD';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      final idx = withDiacritics.indexOf(ch);
      buffer.write(idx >= 0 ? withoutDiacritics[idx] : ch);
    }
    return buffer.toString().toLowerCase().trim();
  }

  List<FoodEntertainmentPlace> _filterPlaces(
    List<FoodEntertainmentPlace> all,
  ) {
    final q = _normalize(_query);
    return all.where((place) {
      if (_selectedCategory != null && place.category != _selectedCategory) {
        return false;
      }
      if (_areaFilter == _AreaFilter.inWard && !place.inWard) {
        return false;
      }
      if (_areaFilter == _AreaFilter.nearby && place.inWard) {
        return false;
      }
      if (q.isEmpty) return true;
      final haystack = _searchCache.putIfAbsent(
        place.id,
        () => _normalize(
          '${place.name} ${place.address} ${place.phone} '
          '${place.category.label} ${place.note} ${place.hours}',
        ),
      );
      return haystack.contains(q);
    }).toList(growable: false);
  }

  Future<void> _call(BuildContext context, String dialPhone) async {
    final opened = await launchUrl(
      Uri(scheme: 'tel', path: dialPhone),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      _showMessage(context, 'Không thể mở trình gọi điện.');
    }
  }

  Future<void> _openGoogleMaps(
    BuildContext context,
    FoodEntertainmentPlace place,
  ) async {
    final query = place.hasCoordinates
        ? '${place.lat},${place.lng}'
        : Uri.encodeComponent('${place.name}, ${place.address}');
    final mapsUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );
    final opened = await launchUrl(
      mapsUri,
      mode: LaunchMode.externalApplication,
    );
    if (opened) {
      unawaited(AppReviewService.recordPositiveAction());
    } else if (context.mounted) {
      _showMessage(context, 'Không thể mở Google Maps.');
    }
  }

  Future<void> _openGoogleSearch(
    BuildContext context,
    FoodEntertainmentPlace place,
  ) async {
    final query = Uri.encodeComponent('${place.name} ${place.address}');
    final searchUri = Uri.parse('https://www.google.com/search?q=$query');
    final opened = await launchUrl(
      searchUri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      _showMessage(context, 'Không thể mở trình duyệt Google.');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openSuggestPlaceSheet() async {
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _SuggestPlaceSheet(section: widget.section),
    );
    if (submitted == true && mounted) {
      _showMessage(
        context,
        'Đã gửi đề xuất thêm địa điểm! Admin sẽ xem xét và duyệt sớm.',
      );
    }
  }

  Future<void> _openReviewSheet(
    FoodEntertainmentPlace place,
    List<FoodPlaceReview> existingReviews,
  ) async {
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _PlaceReviewsSheet(
        place: place,
        initialReviews: existingReviews,
      ),
    );
    await _loadModerationState();
    if (submitted == true && mounted) {
      _showMessage(context, 'Cảm ơn bạn đã gửi đánh giá / phản ánh!');
      unawaited(AppReviewService.recordPositiveAction());
    }
  }

  Future<void> _openReportSheet(FoodEntertainmentPlace place) async {
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _ReportPlaceSheet(place: place),
    );
    if (submitted == true && mounted) {
      _showMessage(
        context,
        'Đã gửi báo cáo cho Admin kiểm tra và cập nhật thông tin!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      children: [
        StreamBuilder<List<FoodPlaceReview>>(
          stream: FoodEntertainmentService.watchAllReviews(),
          builder: (context, reviewSnap) {
            final allReviews = reviewSnap.data ?? const <FoodPlaceReview>[];
            final reviewsByPlace = <String, List<FoodPlaceReview>>{};
            for (final r in allReviews) {
              if (!WardPostModerationService.isReviewVisible(
                reviewId: r.id,
                reviewerName: r.reviewerName,
                state: _moderationState,
              )) {
                continue;
              }
              reviewsByPlace.putIfAbsent(r.placeId, () => []).add(r);
            }

            return FutureBuilder<List<FoodEntertainmentPlace>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Không thể tải dữ liệu Ăn uống - Giải trí: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final allPlaces =
                    snapshot.data ?? const <FoodEntertainmentPlace>[];
                final filtered = _filterPlaces(allPlaces);

                return Column(
                  children: [
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: widget.section.bannerBgColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  widget.section.bannerIcon,
                                  size: 18,
                                  color: widget.section.accentColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    widget.section.bannerText,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: widget.section.accentColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                TextButton.icon(
                                  onPressed: _openSuggestPlaceSheet,
                                  style: TextButton.styleFrom(
                                    backgroundColor: widget.section.accentColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  icon: const Icon(
                                    Icons.add_business_rounded,
                                    size: 15,
                                  ),
                                  label: Text(
                                    widget.section.addButtonShortLabel,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            decoration: InputDecoration(
                              hintText:
                                  'Tìm tên quán, đường (QL1K, Kha Vạn Cân...), SĐT...',
                              prefixIcon:
                                  const Icon(Icons.search_rounded, size: 20),
                              suffixIcon: _query.trim().isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _query = '');
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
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
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _CategoryChip(
                                  label: 'Tất cả (${allPlaces.length})',
                                  icon: Icons.apps_rounded,
                                  color: const Color(0xFF1565C0),
                                  selected: _selectedCategory == null,
                                  onTap: () =>
                                      setState(() => _selectedCategory = null),
                                ),
                                ...widget.section.categories.map((cat) {
                                  final count = allPlaces
                                      .where((p) => p.category == cat)
                                      .length;
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: _CategoryChip(
                                      label: '${cat.label} ($count)',
                                      icon: cat.icon,
                                      color: cat.color,
                                      selected: _selectedCategory == cat,
                                      onTap: () => setState(
                                        () => _selectedCategory = cat,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: _AreaFilter.values.map((filter) {
                                      final selected = _areaFilter == filter;
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 6),
                                        child: ChoiceChip(
                                          label: Text(
                                            filter.label,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: selected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
                                          ),
                                          selected: selected,
                                          visualDensity: VisualDensity.compact,
                                          onSelected: (_) => setState(
                                            () => _areaFilter = filter,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${filtered.length} địa điểm',
                                style: const TextStyle(
                                  fontSize: 12.2,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refresh,
                        child: filtered.isEmpty
                            ? ListView(
                                children: [
                                  const SizedBox(height: 80),
                                  const Icon(
                                    Icons.search_off_rounded,
                                    size: 44,
                                    color: Colors.black26,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Không tìm thấy địa điểm phù hợp.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Center(
                                    child: TextButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {
                                          _query = '';
                                          _selectedCategory = null;
                                          _areaFilter = _AreaFilter.all;
                                        });
                                      },
                                      child: const Text(
                                        'Xem lại tất cả địa điểm',
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                padding:
                                    const EdgeInsets.fromLTRB(14, 12, 14, 88),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final place = filtered[index];
                                  final placeReviews =
                                      reviewsByPlace[place.id] ??
                                          const <FoodPlaceReview>[];
                                  return _PlaceCard(
                                    place: place,
                                    reviews: placeReviews,
                                    onCall: place.hasPhone
                                        ? () => _call(context, place.dialPhone)
                                        : null,
                                    onMaps: () =>
                                        _openGoogleMaps(context, place),
                                    onGoogle: () =>
                                        _openGoogleSearch(context, place),
                                    onReview: () =>
                                        _openReviewSheet(place, placeReviews),
                                    onReport: () => _openReportSheet(place),
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
        Positioned(
          right: 14,
          bottom: 14,
          child: FloatingActionButton.extended(
            heroTag: 'suggest_place_fab_${widget.section.name}',
            backgroundColor: widget.section.accentColor,
            foregroundColor: Colors.white,
            onPressed: _openSuggestPlaceSheet,
            icon: const Icon(Icons.add_business_rounded),
            label: Text(
              widget.section.addFabLabel,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );

    if (!widget.showAppBar) {
      return ColoredBox(color: const Color(0xFFF5F7FA), child: content);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        title: Text(widget.section.title),
        centerTitle: true,
      ),
      body: content,
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color : color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : color,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final FoodEntertainmentPlace place;
  final List<FoodPlaceReview> reviews;
  final VoidCallback? onCall;
  final VoidCallback onMaps;
  final VoidCallback onGoogle;
  final VoidCallback onReview;
  final VoidCallback onReport;

  const _PlaceCard({
    required this.place,
    required this.reviews,
    required this.onCall,
    required this.onMaps,
    required this.onGoogle,
    required this.onReview,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final catColor = place.category.color;
    final avgRating = reviews.isEmpty
        ? 0.0
        : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(place.category.icon, color: catColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _Badge(
                            text: place.category.label,
                            bgColor: catColor.withValues(alpha: 0.12),
                            textColor: catColor,
                          ),
                          _Badge(
                            text: place.areaBadgeText,
                            bgColor: place.inWard
                                ? const Color(0xFFE8F5E9)
                                : const Color(0xFFE3F2FD),
                            textColor: place.inWard
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFF1565C0),
                          ),
                          if (reviews.isNotEmpty)
                            _Badge(
                              text:
                                  '★ ${avgRating.toStringAsFixed(1)} (${reviews.length})',
                              bgColor: const Color(0xFFFFF8E1),
                              textColor: const Color(0xFFF57F17),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 17,
                  color: Colors.black54,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    place.address,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Colors.black87,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.phone_outlined,
                  size: 17,
                  color: place.hasPhone
                      ? const Color(0xFF2E7D32)
                      : Colors.black38,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    place.hasPhone
                        ? place.phone
                        : 'Chưa công khai SĐT trên Google',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          place.hasPhone ? FontWeight.w700 : FontWeight.w400,
                      color: place.hasPhone
                          ? const Color(0xFF1B5E20)
                          : Colors.black45,
                    ),
                  ),
                ),
              ],
            ),
            if (place.hours.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: Colors.black54,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      place.hours,
                      style: const TextStyle(
                        fontSize: 12.8,
                        color: Colors.black87,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (place.note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                place.note,
                style: const TextStyle(
                  fontSize: 12.6,
                  color: Colors.black54,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (onCall != null)
                  FilledButton.icon(
                    onPressed: onCall,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.call_rounded, size: 17),
                    label: const Text('Gọi'),
                  ),
                FilledButton.tonalIcon(
                  onPressed: onMaps,
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.directions_rounded, size: 17),
                  label: const Text('Chỉ đường'),
                ),
                OutlinedButton.icon(
                  onPressed: onGoogle,
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.public_rounded, size: 16),
                  label: const Text('Google'),
                ),
                OutlinedButton.icon(
                  onPressed: onReview,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE65100),
                    side: const BorderSide(color: Color(0xFFFFCC80)),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.rate_review_outlined, size: 16),
                  label: Text(
                    reviews.isEmpty
                        ? 'Đánh giá'
                        : 'Đánh giá (${reviews.length})',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onReport,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFC62828),
                    side: const BorderSide(color: Color(0xFFEF9A9A)),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.flag_outlined, size: 16),
                  label: const Text('Báo cáo'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color bgColor;
  final Color textColor;

  const _Badge({
    required this.text,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

// =========================================================================
// 1. BOTTOM SHEET: NGƯỜI DÙNG ĐỀ XUẤT THÊM QUÁN MỚI (GỬI CHO ADMIN DUYỆT)
// =========================================================================

class _SuggestPlaceSheet extends StatefulWidget {
  final PlaceSection section;

  const _SuggestPlaceSheet({required this.section});

  @override
  State<_SuggestPlaceSheet> createState() => _SuggestPlaceSheetState();
}

class _SuggestPlaceSheetState extends State<_SuggestPlaceSheet> {
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _distanceCtrl = TextEditingController(text: '2');
  final _noteCtrl = TextEditingController();
  final _senderCtrl = TextEditingController();

  late FoodEntertainmentCategory _category;
  bool _inWard = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _category = widget.section.categories.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _distanceCtrl.dispose();
    _noteCtrl.dispose();
    _senderCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final parsedDist =
          double.tryParse(_distanceCtrl.text.trim().replaceAll(',', '.')) ?? 0;
      await FoodEntertainmentService.submitNewPlace(
        name: _nameCtrl.text,
        category: _category,
        address: _addressCtrl.text,
        phone: _phoneCtrl.text,
        inWard: _inWard,
        distanceKm: _inWard ? 0.0 : parsedDist,
        note: _noteCtrl.text,
        submittedBy: _senderCtrl.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Invalid argument(s): ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 4, 18, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Đề xuất thêm quán mới',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Bạn có quán mới mở hoặc quán ngon tại P. Linh Xuân / lân cận ≤ 5km? '
              'Gửi thông tin để Admin duyệt đưa lên ứng dụng.',
              style: TextStyle(fontSize: 13, color: Colors.black54, height: 1.35),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<FoodEntertainmentCategory>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Phân loại *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: widget.section.categories
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Row(
                        children: [
                          Icon(c.icon, size: 18, color: c.color),
                          const SizedBox(width: 8),
                          Text(c.label),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Tên quán *',
                hintText: 'VD: Trà sữa ABC Linh Xuân',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                labelText: 'Địa chỉ cụ thể *',
                hintText: 'VD: 120 Quốc Lộ 1K, P. Linh Xuân, TP. Thủ Đức',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại quán (nếu có)',
                hintText: 'VD: 0909 xxx xxx',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Trong P. Linh Xuân'),
                    selected: _inWard,
                    onSelected: (_) => setState(() => _inWard = true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Lân cận ≤ 5km'),
                    selected: !_inWard,
                    onSelected: (_) => setState(() => _inWard = false),
                  ),
                ),
              ],
            ),
            if (!_inWard) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _distanceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Khoảng cách ước tính đến ranh P. Linh Xuân (km)',
                  hintText: 'Từ 0.5 đến 5 km',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Mô tả ngắn (món nổi bật, giờ mở cửa...)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _senderCtrl,
              decoration: const InputDecoration(
                labelText: 'Tên người gửi (không bắt buộc)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(
                  color: Color(0xFFC62828),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE65100),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  _submitting ? 'Đang gửi...' : 'Gửi cho Admin duyệt',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 2. BOTTOM SHEET: PHẢN ÁNH / ĐÁNH GIÁ QUÁN TRỰC TIẾP TRÊN APP
// =========================================================================

class _PlaceReviewsSheet extends StatefulWidget {
  final FoodEntertainmentPlace place;
  final List<FoodPlaceReview> initialReviews;

  const _PlaceReviewsSheet({
    required this.place,
    required this.initialReviews,
  });

  @override
  State<_PlaceReviewsSheet> createState() => _PlaceReviewsSheetState();
}

class _PlaceReviewsSheetState extends State<_PlaceReviewsSheet> {
  final _nameCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  int _rating = 5;
  bool _submitting = false;
  String? _error;
  ModerationState _moderationState = const ModerationState();

  @override
  void initState() {
    super.initState();
    _loadModeration();
  }

  Future<void> _loadModeration() async {
    final state = await WardPostModerationService.loadState();
    if (!mounted) return;
    setState(() => _moderationState = state);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleTerms(bool? value) async {
    final next = await WardPostModerationService.setAcceptedTerms(
      value ?? false,
    );
    if (!mounted) return;
    setState(() {
      _moderationState = next;
      if (next.acceptedTerms) _error = null;
    });
  }

  void _openUgcTerms() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const LegalPoliciesScreen(
          initialSection: LegalSection.ugcTerms,
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_moderationState.acceptedTerms) {
      setState(() {
        _error =
            'Vui lòng tích đồng ý Quy tắc cộng đồng trước khi gửi đánh giá.';
      });
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await FoodEntertainmentService.submitReview(
        placeId: widget.place.id,
        placeName: widget.place.name,
        rating: _rating,
        comment: _commentCtrl.text,
        reviewerName: _nameCtrl.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Invalid argument(s): ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _handleReviewAction(
    _ReviewMenuAction action,
    FoodPlaceReview rev,
  ) async {
    if (action == _ReviewMenuAction.hide) {
      final next = await WardPostModerationService.hideReview(rev.id);
      if (!mounted) return;
      setState(() => _moderationState = next);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Đã ẩn đánh giá này.')));
      return;
    }

    if (action == _ReviewMenuAction.blockAuthor) {
      final displayAuthor = rev.reviewerName.trim().isEmpty
          ? 'Người dân Linh Xuân'
          : rev.reviewerName.trim();
      final next = await WardPostModerationService.blockReviewer(
        reviewId: rev.id,
        reviewerName: rev.reviewerName,
      );
      if (!mounted) return;
      setState(() => _moderationState = next);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Đã chặn đánh giá từ "$displayAuthor".')),
        );
      return;
    }

    String selectedReason = WardPostModerationService.reportReasons.first;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Báo cáo đánh giá vi phạm'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chọn lý do báo cáo để ẩn ngay đánh giá này và gửi Quản trị viên kiểm tra, gỡ bỏ:',
                style: TextStyle(fontSize: 13.5),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedReason,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Lý do vi phạm',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: WardPostModerationService.reportReasons
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(
                          r,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedReason = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFC62828),
              ),
              child: const Text('Báo cáo & Ẩn'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final next = await WardPostModerationService.reportReview(
        reviewId: rev.id,
        placeId: widget.place.id,
        placeName: widget.place.name,
        reviewerName: rev.reviewerName,
        reason: selectedReason,
      );
      if (!mounted) return;
      setState(() => _moderationState = next);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Đã ẩn đánh giá và gửi báo cáo cho Quản trị viên xử lý trong 24h.',
            ),
          ),
        );
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Vừa xong';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final visibleReviews = widget.initialReviews
        .where(
          (rev) => WardPostModerationService.isReviewVisible(
            reviewId: rev.id,
            reviewerName: rev.reviewerName,
            state: _moderationState,
          ),
        )
        .toList(growable: false);

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 4, 18, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Đánh giá & Phản ánh: ${widget.place.name}',
              style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            const Text(
              'Chọn mức độ hài lòng:',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Row(
              children: List.generate(5, (i) {
                final star = i + 1;
                return IconButton(
                  onPressed: () => setState(() => _rating = star),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                  icon: Icon(
                    star <= _rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: const Color(0xFFFFA000),
                    size: 32,
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Tên của bạn (không bắt buộc)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Nhận xét / Phản ánh chất lượng quán *',
                hintText: 'Chia sẻ trải nghiệm đồ ăn, giá cả, thái độ phục vụ...',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Checkbox(
                  value: _moderationState.acceptedTerms,
                  visualDensity: VisualDensity.compact,
                  onChanged: _toggleTerms,
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _toggleTerms(!_moderationState.acceptedTerms),
                    child: const Text(
                      'Tôi đồng ý tuân thủ Quy tắc cộng đồng (không đăng nội dung sai sự thật, xúc phạm, spam).',
                      style: TextStyle(fontSize: 12.2, height: 1.35),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _openUgcTerms,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Xem quy tắc',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(
                _error!,
                style: const TextStyle(
                  color: Color(0xFFC62828),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE65100),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.rate_review_rounded),
                label: Text(
                  _submitting ? 'Đang gửi...' : 'Gửi đánh giá ngay',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              'Đánh giá từ cộng đồng (${visibleReviews.length})',
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (visibleReviews.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Chưa có đánh giá nào. Hãy là người đầu tiên nhận xét quán này!',
                  style: TextStyle(color: Colors.black54, fontSize: 13),
                ),
              )
            else
              ...visibleReviews.take(15).map(
                    (rev) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.fromLTRB(11, 8, 6, 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  rev.reviewerName.isEmpty
                                      ? 'Người dân Linh Xuân'
                                      : rev.reviewerName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.2,
                                  ),
                                ),
                              ),
                              Text(
                                '${'★' * rev.rating}${'☆' * (5 - rev.rating)}',
                                style: const TextStyle(
                                  color: Color(0xFFFFA000),
                                  fontSize: 13,
                                ),
                              ),
                              PopupMenuButton<_ReviewMenuAction>(
                                tooltip: 'Báo cáo hoặc ẩn đánh giá',
                                icon: const Icon(
                                  Icons.more_vert_rounded,
                                  size: 18,
                                  color: Colors.black54,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 30,
                                  minHeight: 30,
                                ),
                                onSelected: (action) =>
                                    _handleReviewAction(action, rev),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: _ReviewMenuAction.report,
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.flag_outlined,
                                          size: 18,
                                          color: Color(0xFFC62828),
                                        ),
                                        SizedBox(width: 8),
                                        Text('Báo cáo vi phạm'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: _ReviewMenuAction.hide,
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.visibility_off_outlined,
                                          size: 18,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Ẩn đánh giá này'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: _ReviewMenuAction.blockAuthor,
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.person_off_outlined,
                                          size: 18,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Chặn người đánh giá này'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Text(
                              rev.comment,
                              style: const TextStyle(fontSize: 13.2, height: 1.35),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatDate(rev.createdAt),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.black45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 3. BOTTOM SHEET: BÁO CÁO QUÁN ĐÓNG CỬA / ĐỔI ĐỊA CHỈ / ĐỔI SĐT
// =========================================================================

class _ReportPlaceSheet extends StatefulWidget {
  final FoodEntertainmentPlace place;

  const _ReportPlaceSheet({required this.place});

  @override
  State<_ReportPlaceSheet> createState() => _ReportPlaceSheetState();
}

class _ReportPlaceSheetState extends State<_ReportPlaceSheet> {
  final _newAddressCtrl = TextEditingController();
  final _newPhoneCtrl = TextEditingController();
  final _detailsCtrl = TextEditingController();
  final _reporterCtrl = TextEditingController();

  String _reportType = FoodReportType.closed;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _newAddressCtrl.dispose();
    _newPhoneCtrl.dispose();
    _detailsCtrl.dispose();
    _reporterCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await FoodEntertainmentService.submitReport(
        placeId: widget.place.id,
        placeName: widget.place.name,
        reportType: _reportType,
        suggestedAddress: _newAddressCtrl.text,
        suggestedPhone: _newPhoneCtrl.text,
        details: _detailsCtrl.text,
        reporterName: _reporterCtrl.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Invalid argument(s): ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 4, 18, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Báo cáo thay đổi: ${widget.place.name}',
              style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Báo cho Admin biết nếu quán đã đóng cửa, chuyển địa chỉ hoặc đổi số điện thoại để xác nhận và cập nhật.',
              style: TextStyle(fontSize: 13, color: Colors.black54, height: 1.35),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _reportType,
              decoration: const InputDecoration(
                labelText: 'Lý do báo cáo *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(
                  value: FoodReportType.closed,
                  child: Text('Quán đã đóng cửa / ngừng hoạt động'),
                ),
                DropdownMenuItem(
                  value: FoodReportType.changedAddress,
                  child: Text('Quán đã thay đổi địa chỉ'),
                ),
                DropdownMenuItem(
                  value: FoodReportType.changedPhone,
                  child: Text('Quán đã thay đổi số điện thoại'),
                ),
                DropdownMenuItem(
                  value: FoodReportType.other,
                  child: Text('Thông tin khác cần chỉnh sửa'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _reportType = v);
              },
            ),
            if (_reportType == FoodReportType.changedAddress ||
                _reportType == FoodReportType.other) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _newAddressCtrl,
                decoration: InputDecoration(
                  labelText: _reportType == FoodReportType.changedAddress
                      ? 'Địa chỉ mới *'
                      : 'Địa chỉ mới (nếu có)',
                  hintText: 'Nhập địa chỉ mới của quán',
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ],
            if (_reportType == FoodReportType.changedPhone ||
                _reportType == FoodReportType.other) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _newPhoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: _reportType == FoodReportType.changedPhone
                      ? 'Số điện thoại mới *'
                      : 'Số điện thoại mới (nếu có)',
                  hintText: 'Nhập SĐT mới của quán',
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _detailsCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Ghi chú thêm cho Admin',
                hintText: 'VD: Quán đã trả mặt bằng từ tháng này...',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _reporterCtrl,
              decoration: const InputDecoration(
                labelText: 'Tên người báo cáo (không bắt buộc)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(
                  color: Color(0xFFC62828),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.flag_rounded),
                label: Text(
                  _submitting ? 'Đang gửi...' : 'Gửi báo cáo cho Admin',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
