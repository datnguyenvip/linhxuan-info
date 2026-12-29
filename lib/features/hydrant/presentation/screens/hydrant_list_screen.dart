import 'package:flutter/material.dart';

import '../../../../models/hydrant.dart';
import '../../../../services/hydrant_repository.dart';
import '../../../info/presentation/widgets/government_disclaimer_banner.dart';
import 'hydrant_detail_screen.dart';

class HydrantListScreen extends StatefulWidget {
  const HydrantListScreen({super.key});

  @override
  State<HydrantListScreen> createState() => _HydrantListScreenState();
}

class _HydrantListScreenState extends State<HydrantListScreen> {
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Hydrant>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = HydrantRepository.getAll();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = HydrantRepository.getAll();
    });
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _query = '';
    });
  }

  List<Hydrant> _filterItems(List<Hydrant> items) {
    final normalizedQuery = _normalize(_query);

    if (normalizedQuery.isEmpty) {
      return items;
    }

    return items.where((item) {
      final searchableText = _normalize(
        [
          item.id,
          item.code,
          item.name,
          item.address,
          item.quarter,
          item.type,
          item.status,
          item.priority,
          item.managementUnit,
          item.personInCharge,
          item.phone,
          item.note,
        ].join(' '),
      );

      return searchableText.contains(normalizedQuery);
    }).toList();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trụ nước'), centerTitle: true),
      body: FutureBuilder<List<Hydrant>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingState();
          }

          if (snapshot.hasError) {
            return _ErrorState(onRetry: _reload);
          }

          final allItems = snapshot.data ?? const <Hydrant>[];
          final filteredItems = _filterItems(allItems);

          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: GovernmentDisclaimerBanner(compact: true),
              ),
              _SearchSection(
                controller: _searchController,
                query: _query,
                totalCount: allItems.length,
                filteredCount: filteredItems.length,
                onChanged: (value) {
                  setState(() {
                    _query = value;
                  });
                },
                onClear: _clearSearch,
              ),
              Expanded(
                child: filteredItems.isEmpty
                    ? _EmptyState(
                        hasQuery: _query.trim().isNotEmpty,
                        onClear: _clearSearch,
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          final future = HydrantRepository.getAll();

                          setState(() {
                            _future = future;
                          });

                          await future;
                        },
                        child: ListView.separated(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: filteredItems.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final hydrant = filteredItems[index];

                            return _HydrantCard(
                              hydrant: hydrant,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        HydrantDetailScreen(hydrant: hydrant),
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
              hintText: 'Tìm mã trụ, địa chỉ, khu phố...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF1976D2),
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
                  color: Color(0xFF1976D2),
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            hasQuery
                ? '$filteredCount / $totalCount kết quả'
                : '$totalCount trụ nước',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HydrantCard extends StatelessWidget {
  final Hydrant hydrant;
  final VoidCallback onTap;

  const _HydrantCard({required this.hydrant, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final displayCode = hydrant.code.trim().isNotEmpty
        ? hydrant.code.trim()
        : hydrant.name.trim();

    final displayName = hydrant.name.trim() == displayCode
        ? ''
        : hydrant.name.trim();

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
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: Color(0x1FD32F2F),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFFD32F2F),
                    size: 27,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      if (displayName.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                      if (hydrant.address.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.location_on_outlined,
                          text: hydrant.address,
                        ),
                      ],
                      if (hydrant.quarter.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _InfoRow(
                          icon: Icons.location_city_outlined,
                          text: hydrant.quarter,
                        ),
                      ],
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              height: 1.35,
              color: Colors.black54,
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

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorState({required this.onRetry});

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
            const Text(
              'Không thể tải danh sách trụ nước',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                  : Icons.local_fire_department_outlined,
              size: 72,
              color: Colors.black26,
            ),
            const SizedBox(height: 18),
            Text(
              hasQuery ? 'Không tìm thấy trụ nước' : 'Chưa có dữ liệu trụ nước',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              hasQuery
                  ? 'Thử tìm bằng mã trụ, địa chỉ hoặc khu phố.'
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
