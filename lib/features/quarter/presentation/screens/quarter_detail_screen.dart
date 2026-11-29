import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/quarter.dart';
import '../../../../models/ward_info.dart';
import '../../../../services/quarter_boundary_service.dart';
import 'quarter_map_screen.dart';

class QuarterDetailScreen extends StatefulWidget {
  final Quarter quarter;

  const QuarterDetailScreen({super.key, required this.quarter});

  @override
  State<QuarterDetailScreen> createState() => _QuarterDetailScreenState();
}

class _QuarterDetailScreenState extends State<QuarterDetailScreen> {
  late final Future<List<QuarterBoundary>> _boundariesFuture;

  Quarter get quarter => widget.quarter;

  bool get _hasCoordinates {
    return quarter.latitude != 0 && quarter.longitude != 0;
  }

  int? get _quarterNumber {
    return QuarterBoundaryService.extractQuarterNumber(
      '${quarter.id} ${quarter.name}',
    );
  }

  @override
  void initState() {
    super.initState();
    _boundariesFuture = QuarterBoundaryService.loadAll();
  }

  Future<void> _openUrl(
    BuildContext context,
    String url,
    String errorMessage,
  ) async {
    try {
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );

      if (!opened && context.mounted) {
        _showMessage(context, errorMessage);
      }
    } catch (_) {
      if (context.mounted) {
        _showMessage(context, errorMessage);
      }
    }
  }

  Future<void> _openDirections(BuildContext context) async {
    if (!_hasCoordinates) {
      _showMessage(context, 'Khu phố chưa có tọa độ chỉ đường.');
      return;
    }

    await _openUrl(
      context,
      quarter.directionsUrl,
      'Không thể mở ứng dụng bản đồ.',
    );
  }

  void _openFullMap(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuarterMapScreen(
          initialQuarter: quarter,
          initialQuarterNumber: _quarterNumber,
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _value(String value, {String fallback = 'Chưa cập nhật'}) {
    final text = value.trim();
    return text.isEmpty ? fallback : text;
  }

  String _formatArea(double value) {
    if (value <= 0) return 'Chưa cập nhật';
    return '${value.toStringAsFixed(2)} ha';
  }

  String _formatHouseholds(int value) {
    if (value <= 0) return 'Chưa cập nhật';
    return '$value hộ';
  }

  @override
  Widget build(BuildContext context) {
    final merger = WardInfoData.findByQuarterIdOrName(
      '${quarter.id} ${quarter.name}',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(quarter.name),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Mở bản đồ toàn màn hình',
            onPressed: () => _openFullMap(context),
            icon: const Icon(Icons.map_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _QuarterHeaderCard(
            name: quarter.name,
            id: quarter.id,
            address: _value(quarter.address),
          ),
          const SizedBox(height: 16),

          _QuarterMapCard(
            quarter: quarter,
            quarterNumber: _quarterNumber,
            boundariesFuture: _boundariesFuture,
            onExpandMap: () => _openFullMap(context),
            onOpenGoogleMyMaps: (center) => _openUrl(
              context,
              QuarterBoundaryService.googleMyMapsViewerUrl(
                center: center,
                zoom: 16,
              ),
              'Không thể mở Google My Maps.',
            ),
          ),
          const SizedBox(height: 16),

          _SectionCard(
            title: 'Thông tin chung',
            child: Column(
              children: [
                if (merger != null)
                  _InfoRow(
                    icon: Icons.merge_type_rounded,
                    label: 'Sáp nhập từ (7/2026)',
                    value: merger.oldQuartersSentence,
                  ),
                _InfoRow(
                  icon: Icons.square_foot_rounded,
                  label: 'Diện tích',
                  value: _formatArea(quarter.areaHa),
                ),
                _InfoRow(
                  icon: Icons.home_outlined,
                  label: 'Số hộ gia đình',
                  value: _formatHouseholds(quarter.households),
                ),
                _InfoRow(
                  icon: Icons.place_outlined,
                  label: 'Địa chỉ',
                  value: _value(quarter.address),
                ),
                if (merger != null) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: merger.oldNumbers.map((oldNumber) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8EAF6),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Khu phố $oldNumber cũ',
                            style: const TextStyle(
                              color: Color(0xFF3949AB),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      }).toList(growable: false),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionCard(
            title: 'Nhân sự phụ trách',
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Trưởng khu phố',
                  value: _value(quarter.leader),
                ),
                _InfoRow(
                  icon: Icons.account_circle_outlined,
                  label: 'Bí thư khu phố',
                  value: _value(quarter.secretary),
                ),
                const SizedBox(height: 8),
                const Divider(height: 1),
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'CSKV phụ trách',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 12),
                if (quarter.officers.isEmpty)
                  const _EmptyOfficerState()
                else
                  ...quarter.officers.map(
                    (officer) => _OfficerRow(officer: officer),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _DirectionsCard(
            enabled: _hasCoordinates,
            onPressed: () => _openDirections(context),
          ),
        ],
      ),
    );
  }
}

class _QuarterMapCard extends StatelessWidget {
  final Quarter quarter;
  final int? quarterNumber;
  final Future<List<QuarterBoundary>> boundariesFuture;
  final VoidCallback onExpandMap;
  final ValueChanged<LatLng?> onOpenGoogleMyMaps;

  const _QuarterMapCard({
    required this.quarter,
    required this.quarterNumber,
    required this.boundariesFuture,
    required this.onExpandMap,
    required this.onOpenGoogleMyMaps,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
              const Icon(
                Icons.map_rounded,
                color: Color(0xFF1976D2),
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Bản đồ ranh giới ${quarter.name}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<QuarterBoundary>>(
            future: boundariesFuture,
            builder: (context, snapshot) {
              final boundaries = snapshot.data ?? const <QuarterBoundary>[];
              final currentBoundary = quarterNumber == null
                  ? null
                  : boundaries.cast<QuarterBoundary?>().firstWhere(
                        (b) => b?.number == quarterNumber,
                        orElse: () => null,
                      );

              final fallbackCenter =
                  quarter.latitude != 0 && quarter.longitude != 0
                      ? LatLng(quarter.latitude, quarter.longitude)
                      : QuarterBoundaryService.wardCenter;

              final centerPoint = currentBoundary?.center ?? fallbackCenter;

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F6FB),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(child: CircularProgressIndicator()),
                );
              }

              final polygons = boundaries.map((b) {
                final isSelected = b.number == quarterNumber;
                return Polygon(
                  points: b.polygon,
                  color: isSelected
                      ? const Color(0xFF1976D2).withValues(alpha: 0.28)
                      : const Color(0xFF3949AB).withValues(alpha: 0.06),
                  borderColor: isSelected
                      ? const Color(0xFF0D47A1)
                      : const Color(0xFF3949AB).withValues(alpha: 0.45),
                  borderStrokeWidth: isSelected ? 3.0 : 1.1,
                );
              }).toList(growable: false);

              final markers = <Marker>[
                Marker(
                  point: centerPoint,
                  width: 96,
                  height: 36,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D47A1),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      quarter.id.isNotEmpty ? quarter.id : quarter.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ];

              return Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 235,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          FlutterMap(
                            options: MapOptions(
                              initialCameraFit: currentBoundary != null
                                  ? CameraFit.bounds(
                                      bounds: currentBoundary.bounds,
                                      padding: const EdgeInsets.all(26),
                                    )
                                  : null,
                              initialCenter: centerPoint,
                              initialZoom: 15.2,
                              minZoom: 11.5,
                              maxZoom: 18.5,
                              interactionOptions: const InteractionOptions(
                                flags: InteractiveFlag.pinchZoom |
                                    InteractiveFlag.drag |
                                    InteractiveFlag.doubleTapZoom,
                              ),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName:
                                    'vn.dodacdat.linhxuansmartmap',
                              ),
                              if (polygons.isNotEmpty)
                                PolygonLayer(polygons: polygons),
                              MarkerLayer(markers: markers),
                            ],
                          ),
                          Positioned(
                            right: 10,
                            top: 10,
                            child: Material(
                              color: Colors.white.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(12),
                              elevation: 2,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: onExpandMap,
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 7,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.open_in_full_rounded,
                                        size: 16,
                                        color: Color(0xFF1976D2),
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'Toàn màn hình',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1976D2),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: onExpandMap,
                          icon: const Icon(Icons.layers_rounded, size: 19),
                          label: const Text('Bản đồ 18 KP'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => onOpenGoogleMyMaps(centerPoint),
                          icon: const Icon(Icons.open_in_new_rounded, size: 18),
                          label: const Text('Google My Maps'),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuarterHeaderCard extends StatelessWidget {
  final String name;
  final String id;
  final String address;

  const _QuarterHeaderCard({
    required this.name,
    required this.id,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8EAF6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_city_rounded,
                  color: Color(0xFF3949AB),
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 22,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      id,
                      style: const TextStyle(
                        color: Colors.black54,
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
          const Divider(height: 1),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 20,
                color: Colors.black45,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  address,
                  style: TextStyle(
                    color: address == 'Chưa cập nhật'
                        ? Colors.black38
                        : Colors.black54,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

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
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final missing = value.trim().isEmpty || value == 'Chưa cập nhật';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 21, color: const Color(0xFF1976D2)),
          const SizedBox(width: 11),
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54, height: 1.35),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: missing ? Colors.black38 : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfficerRow extends StatelessWidget {
  final QuarterOfficer officer;

  const _OfficerRow({required this.officer});

  bool get _hasPhone {
    final phone = officer.phone.trim();
    return phone.isNotEmpty && phone.toLowerCase() != 'chưa cập nhật';
  }

  Future<void> _call(BuildContext context) async {
    if (!_hasPhone) return;

    final normalizedPhone = officer.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (normalizedPhone.isEmpty) return;

    try {
      final opened = await launchUrl(Uri(scheme: 'tel', path: normalizedPhone));
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Không thể mở trình gọi điện.')),
          );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Không thể mở trình gọi điện.')),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF1976D2).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.badge_outlined, size: 21, color: Color(0xFF1976D2)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  officer.name.trim().isEmpty
                      ? 'Chưa cập nhật'
                      : officer.name.trim(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                if (_hasPhone) ...[
                  const SizedBox(height: 3),
                  Text(
                    officer.phone.trim(),
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 13.5,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_hasPhone) ...[
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Gọi ${officer.name}',
              onPressed: () => _call(context),
              icon: const Icon(Icons.phone_rounded),
              color: const Color(0xFF1976D2),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyOfficerState extends StatelessWidget {
  const _EmptyOfficerState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.person_off_outlined, color: Colors.black38),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Chưa cập nhật CSKV phụ trách.',
              style: TextStyle(color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionsCard extends StatelessWidget {
  final bool enabled;
  final VoidCallback onPressed;

  const _DirectionsCard({required this.enabled, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.25)),
        ),
        child: const Row(
          children: [
            Icon(Icons.location_off_outlined, color: Colors.orange),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Khu phố chưa có tọa độ để chỉ đường.',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    }

    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.directions_rounded),
      label: const Text('Chỉ đường Google Maps'),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
