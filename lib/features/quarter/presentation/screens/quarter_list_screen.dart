import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../models/quarter.dart';
import '../../../../models/ward_info.dart';
import '../../../../services/app_review_service.dart';
import '../../../../services/quarter_service.dart';
import '../../../info/presentation/widgets/government_disclaimer_banner.dart';
import 'quarter_detail_screen.dart';
import 'quarter_map_screen.dart';

class QuarterListScreen extends StatefulWidget {
  final bool showAppBar;

  const QuarterListScreen({super.key, this.showAppBar = true});

  @override
  State<QuarterListScreen> createState() => _QuarterListScreenState();
}

class _QuarterListScreenState extends State<QuarterListScreen> {
  final QuarterService _service = QuarterService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Quarter>> _quartersFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _quartersFuture = _service.loadQuarters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final future = _service.loadQuarters();

    setState(() {
      _quartersFuture = future;
    });

    await future;
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _query = '';
    });
  }

  List<Quarter> _filter(List<Quarter> quarters) {
    final normalizedQuery = _normalize(_query);

    if (normalizedQuery.isEmpty) {
      return quarters;
    }

    final parsedNumber = WardInfoData.parseQuarterNumberQuery(_query);
    final oldMatchMerger = parsedNumber == null
        ? null
        : WardInfoData.findByOldNumber(parsedNumber);

    final matched = quarters.where((quarter) {
      final quarterNumber = _extractNumber('${quarter.id} ${quarter.name}');
      final quarterInt = int.tryParse(quarterNumber);
      final merger = quarterInt == null
          ? null
          : WardInfoData.findByNewNumber(quarterInt);

      if (oldMatchMerger != null && quarterInt == oldMatchMerger.newNumber) {
        return true;
      }

      final oldQuarterTokens = merger == null
          ? const <String>[]
          : merger.oldNumbers.expand(
              (n) => [
                'kp$n',
                'khupho$n',
                'khu$n',
                '${n}cu',
                'kp${n}cu',
                'khupho${n}cu',
              ],
            );

      final searchableText = _normalize(
        [
          quarter.id,
          quarter.name,
          quarter.address,
          quarter.leader,
          quarter.secretary,
          ...quarter.officers.map((officer) => officer.searchText),
          quarterNumber,
          quarterNumber.isEmpty ? '' : 'kp$quarterNumber',
          quarterNumber.isEmpty ? '' : 'khupho$quarterNumber',
          quarterNumber.isEmpty ? '' : 'khu$quarterNumber',
          ...oldQuarterTokens,
        ].join(' '),
      );

      return searchableText.contains(normalizedQuery);
    }).toList();

    if (parsedNumber != null) {
      matched.sort((a, b) {
        final aNum = int.tryParse(_extractNumber('${a.id} ${a.name}')) ?? 9999;
        final bNum = int.tryParse(_extractNumber('${b.id} ${b.name}')) ?? 9999;

        int rank(int num) {
          if (num == parsedNumber) return 0;
          if (oldMatchMerger != null && num == oldMatchMerger.newNumber) {
            return 1;
          }
          return 2;
        }

        final byRank = rank(aNum).compareTo(rank(bNum));
        return byRank != 0 ? byRank : aNum.compareTo(bNum);
      });
    }

    return matched;
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .trim()
        .replaceAll('đ', 'd')
        .replaceAll(RegExp(r'[àáạảãâầấậẩẫăằắặẳẵ]'), 'a')
        .replaceAll(RegExp(r'[èéẹẻẽêềếệểễ]'), 'e')
        .replaceAll(RegExp(r'[ìíịỉĩ]'), 'i')
        .replaceAll(RegExp(r'[òóọỏõôồốộổỗơờớợởỡ]'), 'o')
        .replaceAll(RegExp(r'[ùúụủũưừứựửữ]'), 'u')
        .replaceAll(RegExp(r'[ỳýỵỷỹ]'), 'y')
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  String _extractNumber(String value) {
    final match = RegExp(r'\d+').firstMatch(value);

    if (match == null) {
      return '';
    }

    return int.tryParse(match.group(0) ?? '')?.toString() ?? '';
  }

  String _formatArea(double value) {
    if (value <= 0) {
      return 'Chưa cập nhật';
    }

    return '${value.toStringAsFixed(2)} ha';
  }

  String _formatHouseholds(int value) {
    if (value <= 0) {
      return 'Chưa cập nhật';
    }

    return '$value hộ';
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<List<Quarter>>(
        future: _quartersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingState();
          }

          if (snapshot.hasError) {
            return _ErrorView(
              message: 'Không thể đọc dữ liệu khu phố.',
              onRetry: _reload,
            );
          }

          final allQuarters = snapshot.data ?? const <Quarter>[];
          final filteredQuarters = _filter(allQuarters);
          final parsedOldNumber = WardInfoData.parseQuarterNumberQuery(_query);
          final oldQuarterMerger = parsedOldNumber == null
              ? null
              : WardInfoData.findByOldNumber(parsedOldNumber);
          Quarter? mappedQuarter;
          if (oldQuarterMerger != null) {
            for (final q in allQuarters) {
              final num = int.tryParse(_extractNumber('${q.id} ${q.name}'));
              if (num == oldQuarterMerger.newNumber) {
                mappedQuarter = q;
                break;
              }
            }
          }

          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: GovernmentDisclaimerBanner(compact: true),
              ),
              _SearchSection(
                controller: _searchController,
                query: _query,
                totalCount: allQuarters.length,
                filteredCount: filteredQuarters.length,
                onChanged: (value) {
                  setState(() {
                    _query = value;
                  });
                },
                onClear: _clearSearch,
              ),
              if (parsedOldNumber != null && oldQuarterMerger != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: _OldToNewBanner(
                    oldNumber: parsedOldNumber,
                    merger: oldQuarterMerger,
                    onTap: mappedQuarter == null
                        ? null
                        : () {
                            unawaited(AppReviewService.recordPositiveAction());
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => QuarterDetailScreen(
                                  quarter: mappedQuarter!,
                                ),
                              ),
                            );
                          },
                  ),
                ),
              Expanded(
                child: filteredQuarters.isEmpty
                    ? _EmptyState(
                        hasQuery: _query.trim().isNotEmpty,
                        onClear: _clearSearch,
                      )
                    : RefreshIndicator(
                        onRefresh: _reload,
                        child: ListView.separated(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: filteredQuarters.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final quarter = filteredQuarters[index];
                            final quarterNum = int.tryParse(
                              _extractNumber('${quarter.id} ${quarter.name}'),
                            );
                            final merger = quarterNum == null
                                ? null
                                : WardInfoData.findByNewNumber(quarterNum);

                            return _QuarterCard(
                              quarter: quarter,
                              merger: merger,
                              matchedOldNumber: parsedOldNumber != null &&
                                      merger != null &&
                                      merger.oldNumbers
                                          .contains(parsedOldNumber)
                                  ? parsedOldNumber
                                  : null,
                              households: _formatHouseholds(quarter.households),
                              area: _formatArea(quarter.areaHa),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        QuarterDetailScreen(quarter: quarter),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      );

    if (!widget.showAppBar) return body;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Khu phố'),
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
      body: body,
    );
  }
}

class _OldToNewBanner extends StatelessWidget {
  final int oldNumber;
  final QuarterMergerInfo merger;
  final VoidCallback? onTap;

  const _OldToNewBanner({
    required this.oldNumber,
    required this.merger,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFE3F2FD),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              const Icon(
                Icons.swap_horiz_rounded,
                color: Color(0xFF1565C0),
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Khu phố $oldNumber cũ → ${merger.newName} mới',
                      style: const TextStyle(
                        color: Color(0xFF0D47A1),
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Chạm để xem bản đồ ranh giới & thông tin ${merger.newName}',
                      style: const TextStyle(
                        color: Color(0xFF1565C0),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF1565C0),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchSection extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final int totalCount;
  final int filteredCount;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchSection({
    required this.controller,
    required this.query,
    required this.totalCount,
    required this.filteredCount,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasQuery = query.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Tìm KP mới (1-18), KP cũ (1-63), CSKV...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF3949AB),
              ),
              suffixIcon: hasQuery
                  ? IconButton(
                      tooltip: 'Xóa tìm kiếm',
                      onPressed: onClear,
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  color: Colors.black.withValues(alpha: 0.05),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(
                  color: Color(0xFF3949AB),
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            hasQuery
                ? '$filteredCount / $totalCount kết quả'
                : '$totalCount khu phố • Chạm vào khu phố để xem bản đồ & chi tiết',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuarterCard extends StatelessWidget {
  final Quarter quarter;
  final QuarterMergerInfo? merger;
  final int? matchedOldNumber;
  final String households;
  final String area;
  final VoidCallback onTap;

  const _QuarterCard({
    required this.quarter,
    required this.merger,
    required this.matchedOldNumber,
    required this.households,
    required this.area,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final leader = quarter.leader.trim().isEmpty
        ? 'Chưa cập nhật'
        : quarter.leader.trim();

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8EAF6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_city_rounded,
                    color: Color(0xFF3949AB),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              quarter.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F2FD),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.map_outlined,
                                  size: 13,
                                  color: Color(0xFF1565C0),
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'Bản đồ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1565C0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        merger == null
                            ? quarter.id
                            : '${quarter.id} • ${merger!.compactOldQuarters}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF3949AB),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (matchedOldNumber != null) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Bao gồm Khu phố $matchedOldNumber cũ',
                            style: const TextStyle(
                              color: Color(0xFF2E7D32),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      _InfoLine(icon: Icons.home_outlined, text: households),
                      const SizedBox(height: 6),
                      _InfoLine(icon: Icons.square_foot_rounded, text: area),
                      const SizedBox(height: 6),
                      _InfoLine(
                        icon: Icons.person_outline_rounded,
                        text: 'Trưởng KP: $leader',
                        muted: leader == 'Chưa cập nhật',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.black38,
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

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool muted;

  const _InfoLine({required this.icon, required this.text, this.muted = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: Colors.black45),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: muted ? Colors.black38 : Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasQuery;
  final VoidCallback onClear;

  const _EmptyState({required this.hasQuery, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasQuery
                  ? Icons.search_off_rounded
                  : Icons.location_city_outlined,
              size: 72,
              color: Colors.black26,
            ),
            const SizedBox(height: 18),
            Text(
              hasQuery ? 'Không tìm thấy khu phố' : 'Chưa có dữ liệu khu phố',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              hasQuery
                  ? 'Thử tìm bằng số KP mới (1-18), KP cũ (1-63), tên nhân sự hoặc CSKV.'
                  : 'Danh sách sẽ xuất hiện khi dữ liệu được bổ sung.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, height: 1.4),
            ),
            if (hasQuery) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
                label: const Text('Xóa từ khóa'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vui lòng thử tải lại dữ liệu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tải lại'),
            ),
          ],
        ),
      ),
    );
  }
}
