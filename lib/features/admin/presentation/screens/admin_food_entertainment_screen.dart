import 'package:flutter/material.dart';

import '../../../../models/food_entertainment_place.dart';
import '../../../../services/food_entertainment_service.dart';

class AdminFoodEntertainmentScreen extends StatefulWidget {
  const AdminFoodEntertainmentScreen({super.key});

  @override
  State<AdminFoodEntertainmentScreen> createState() =>
      _AdminFoodEntertainmentScreenState();
}

class _AdminFoodEntertainmentScreenState
    extends State<AdminFoodEntertainmentScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  List<FoodEntertainmentPlace> _bundled = const [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    FoodEntertainmentService.loadBundledPlaces().then((list) {
      if (mounted) setState(() => _bundled = list);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Map<String, FoodEntertainmentPlace> _mergeAll(
    List<FoodEntertainmentPlace> firestorePlaces,
  ) {
    final map = <String, FoodEntertainmentPlace>{
      for (final p in _bundled) p.id: p,
    };
    for (final p in firestorePlaces) {
      if (p.status == FoodPlaceStatus.approved) {
        map[p.id] = p;
      }
    }
    return map;
  }

  Future<void> _openEditPlaceDialog({FoodEntertainmentPlace? existing}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _AdminEditPlaceSheet(existing: existing),
    );
    if (saved == true) {
      _msg(existing == null ? 'Đã thêm quán mới.' : 'Đã lưu thay đổi quán.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<FoodEntertainmentPlace>>(
      stream: FoodEntertainmentService.watchAllPlacesForAdmin(),
      builder: (context, placeSnap) {
        final firestorePlaces =
            placeSnap.data ?? const <FoodEntertainmentPlace>[];
        final pendingPlaces = firestorePlaces
            .where((p) => p.status == FoodPlaceStatus.pending)
            .toList(growable: false);
        final mergedMap = _mergeAll(firestorePlaces);
        final mergedList = mergedMap.values.toList(growable: false);

        return StreamBuilder<List<FoodPlaceReport>>(
          stream: FoodEntertainmentService.watchReportsForAdmin(),
          builder: (context, reportSnap) {
            final allReports = reportSnap.data ?? const <FoodPlaceReport>[];
            final pendingReports = allReports
                .where((r) => r.status == 'pending')
                .toList(growable: false);

            return Scaffold(
              appBar: AppBar(
                title: const Text('Quản trị Tiện ích & Địa điểm'),
                actions: [
                  IconButton(
                    tooltip: 'Thêm địa điểm trực tiếp',
                    onPressed: () => _openEditPlaceDialog(),
                    icon: const Icon(Icons.add_business_rounded),
                  ),
                ],
                bottom: TabBar(
                  controller: _tabController,
                  tabs: [
                    Tab(text: 'Chờ duyệt (${pendingPlaces.length})'),
                    Tab(text: 'Báo cáo (${pendingReports.length})'),
                    Tab(text: 'Tất cả (${mergedList.length})'),
                  ],
                ),
              ),
              body: TabBarView(
                controller: _tabController,
                children: [
                  _buildPendingPlacesTab(pendingPlaces),
                  _buildReportsTab(allReports, mergedMap),
                  _buildAllPlacesTab(mergedList),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPendingPlacesTab(List<FoodEntertainmentPlace> pendingPlaces) {
    if (pendingPlaces.isEmpty) {
      return const Center(
        child: Text(
          'Hiện không có quán mới nào chờ duyệt.',
          style: TextStyle(color: Colors.black54),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: pendingPlaces.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final place = pendingPlaces[index];
        return Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(place.category.icon, color: place.category.color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        place.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Chip(
                      label: Text(
                        place.category.label,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Địa chỉ: ${place.address}'),
                if (place.phone.isNotEmpty) Text('SĐT: ${place.phone}'),
                Text('Phạm vi: ${place.areaBadgeText}'),
                if (place.note.isNotEmpty) Text('Ghi chú: ${place.note}'),
                if (place.submittedBy.isNotEmpty)
                  Text(
                    'Người gửi: ${place.submittedBy}',
                    style: const TextStyle(color: Colors.black54, fontSize: 12.5),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () async {
                        await FoodEntertainmentService.approvePlace(place.id);
                        _msg('Đã duyệt "${place.name}" lên ứng dụng.');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.check_rounded, size: 17),
                      label: const Text('Duyệt ngay'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openEditPlaceDialog(existing: place),
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Sửa & Duyệt'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await FoodEntertainmentService.deletePlace(place.id);
                        _msg('Đã từ chối và xóa đề xuất "${place.name}".');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFC62828),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 17),
                      label: const Text('Xóa'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReportsTab(
    List<FoodPlaceReport> reports,
    Map<String, FoodEntertainmentPlace> mergedMap,
  ) {
    if (reports.isEmpty) {
      return const Center(
        child: Text(
          'Chưa có báo cáo thay đổi nào từ người dùng.',
          style: TextStyle(color: Colors.black54),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: reports.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final report = reports[index];
        final isPending = report.status == 'pending';
        final currentPlace = mergedMap[report.placeId];

        return Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.flag_rounded,
                      color: isPending
                          ? const Color(0xFFC62828)
                          : Colors.black38,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        report.placeName,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isPending
                            ? const Color(0xFFFFEBEE)
                            : const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isPending
                            ? 'Chờ xử lý'
                            : (report.status == 'resolved'
                                ? 'Đã áp dụng'
                                : 'Đã bỏ qua'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isPending
                              ? const Color(0xFFC62828)
                              : const Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Loại báo cáo: ${FoodReportType.labelOf(report.reportType)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (report.suggestedAddress.isNotEmpty)
                  Text('Địa chỉ mới đề xuất: ${report.suggestedAddress}'),
                if (report.suggestedPhone.isNotEmpty)
                  Text('SĐT mới đề xuất: ${report.suggestedPhone}'),
                if (report.details.isNotEmpty)
                  Text('Ghi chú: ${report.details}'),
                if (report.reporterName.isNotEmpty)
                  Text(
                    'Người báo cáo: ${report.reporterName}',
                    style: const TextStyle(color: Colors.black54, fontSize: 12.5),
                  ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (isPending && currentPlace != null)
                      FilledButton.icon(
                        onPressed: () async {
                          await FoodEntertainmentService.applyReportAndResolve(
                            report: report,
                            basePlace: currentPlace,
                          );
                          _msg('Đã xác nhận & cập nhật "${report.placeName}".');
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.check_circle_outline, size: 17),
                        label: Text(
                          report.reportType == FoodReportType.closed
                              ? 'Xác nhận đóng cửa'
                              : 'Xác nhận & Cập nhật',
                        ),
                      ),
                    if (isPending)
                      OutlinedButton(
                        onPressed: () async {
                          await FoodEntertainmentService.dismissReport(
                            report.id,
                          );
                          _msg('Đã bỏ qua báo cáo.');
                        },
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Bỏ qua'),
                      ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await FoodEntertainmentService.deleteReport(report.id);
                        _msg('Đã xóa báo cáo.');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFC62828),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Xóa'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAllPlacesTab(List<FoodEntertainmentPlace> places) {
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: places.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final place = places[index];
        return Card(
          elevation: 0,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: place.category.color.withValues(alpha: 0.14),
              child: Icon(place.category.icon, color: place.category.color),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    place.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (place.isClosed)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Đã đóng cửa',
                      style: TextStyle(
                        color: Color(0xFFC62828),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            subtitle: Text(
              '${place.address}${place.phone.isNotEmpty ? '\nSĐT: ${place.phone}' : ''}',
            ),
            trailing: IconButton(
              tooltip: 'Chỉnh sửa',
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => _openEditPlaceDialog(existing: place),
            ),
          ),
        );
      },
    );
  }
}

class _AdminEditPlaceSheet extends StatefulWidget {
  final FoodEntertainmentPlace? existing;

  const _AdminEditPlaceSheet({this.existing});

  @override
  State<_AdminEditPlaceSheet> createState() => _AdminEditPlaceSheetState();
}

class _AdminEditPlaceSheetState extends State<_AdminEditPlaceSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _distCtrl;
  late final TextEditingController _noteCtrl;

  late FoodEntertainmentCategory _category;
  late bool _inWard;
  late bool _isClosed;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _addressCtrl = TextEditingController(text: e?.address ?? '');
    _phoneCtrl = TextEditingController(text: e?.phone ?? '');
    _distCtrl = TextEditingController(
      text: e == null ? '0' : e.distanceKm.toString(),
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _category = e?.category ?? FoodEntertainmentCategory.quanAn;
    _inWard = e?.inWard ?? true;
    _isClosed = e?.isClosed ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _distCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _addressCtrl.text.trim().isEmpty) {
      return;
    }
    setState(() => _saving = true);
    try {
      final dist =
          double.tryParse(_distCtrl.text.trim().replaceAll(',', '.')) ?? 0.0;
      final place = FoodEntertainmentPlace(
        id: widget.existing?.id ?? '',
        name: _nameCtrl.text.trim(),
        category: _category,
        address: _addressCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        inWard: _inWard,
        distanceKm: _inWard ? 0.0 : dist,
        note: _noteCtrl.text.trim(),
        status: FoodPlaceStatus.approved,
        isClosed: _isClosed,
        submittedBy: widget.existing?.submittedBy ?? 'Admin',
        createdAt: widget.existing?.createdAt,
      );
      await FoodEntertainmentService.upsertPlaceByAdmin(place);
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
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
              widget.existing == null
                  ? 'Admin thêm quán mới'
                  : 'Chỉnh sửa & duyệt quán',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<FoodEntertainmentCategory>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Loại hình',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: FoodEntertainmentCategory.values
                  .map(
                    (c) => DropdownMenuItem(value: c, child: Text(c.label)),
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
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                labelText: 'Địa chỉ *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Nằm trong Phường Linh Xuân'),
              value: _inWard,
              onChanged: (v) => setState(() => _inWard = v),
            ),
            if (!_inWard) ...[
              TextField(
                controller: _distCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Khoảng cách (km)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Đánh dấu đã đóng cửa (ẩn khỏi danh sách)'),
              value: _isClosed,
              onChanged: (v) => setState(() => _isClosed = v),
            ),
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Ghi chú',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Đang lưu...' : 'Lưu & Hiển thị'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
