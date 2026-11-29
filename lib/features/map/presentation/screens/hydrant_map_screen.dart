import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/hydrant.dart';
import '../../../../services/hydrant_repository.dart';
import '../../../hydrant/presentation/screens/hydrant_detail_screen.dart';

class HydrantMapScreen extends StatefulWidget {
  const HydrantMapScreen({super.key});

  @override
  State<HydrantMapScreen> createState() => _HydrantMapScreenState();
}

class _HydrantMapScreenState extends State<HydrantMapScreen> {
  final MapController _mapController = MapController();

  late Future<List<Hydrant>> _hydrantsFuture;

  static const LatLng _linhXuanCenter = LatLng(10.8725, 106.7680);

  @override
  void initState() {
    super.initState();
    _hydrantsFuture = HydrantRepository.getAll();
  }

  Future<void> _reload() async {
    final future = HydrantRepository.getAll();

    setState(() {
      _hydrantsFuture = future;
    });

    await future;
  }

  void _resetMap() {
    _mapController.move(_linhXuanCenter, 14.2);
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bản đồ trụ nước'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Tải lại dữ liệu',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<Hydrant>>(
        future: _hydrantsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingState();
          }

          if (snapshot.hasError) {
            return _ErrorState(onRetry: _reload);
          }

          final allHydrants = snapshot.data ?? const <Hydrant>[];

          final validHydrants = allHydrants
              .where((hydrant) {
                return hydrant.latitude != 0 && hydrant.longitude != 0;
              })
              .toList(growable: false);

          final markers = validHydrants
              .map((hydrant) {
                return Marker(
                  point: LatLng(hydrant.latitude, hydrant.longitude),
                  width: 52,
                  height: 52,
                  child: GestureDetector(
                    onTap: () => _showHydrantSheet(context, hydrant),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _statusColor(hydrant.status),
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.local_fire_department_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                );
              })
              .toList(growable: false);

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _linhXuanCenter,
                  initialZoom: 14.2,
                  minZoom: 11,
                  maxZoom: 19,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'vn.dodacdat.linhxuansmartmap',
                  ),
                  MarkerClusterLayerWidget(
                    options: MarkerClusterLayerOptions(
                      maxClusterRadius: 45,
                      size: const Size(52, 52),
                      markers: markers,
                      builder: (context, clusterMarkers) {
                        return Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF1976D2),
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              clusterMarkers.length.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              Positioned(
                left: 12,
                right: 12,
                top: 12,
                child: _MapSummaryCard(
                  visibleCount: validHydrants.length,
                  totalCount: allHydrants.length,
                ),
              ),

              Positioned(
                right: 16,
                bottom: 24,
                child: FloatingActionButton.small(
                  heroTag: 'reset_map',
                  tooltip: 'Về trung tâm Phường Linh Xuân',
                  onPressed: _resetMap,
                  child: const Icon(Icons.center_focus_strong_rounded),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showHydrantSheet(BuildContext context, Hydrant hydrant) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _statusColor(
                        hydrant.status,
                      ).withValues(alpha: 0.12),
                    ),
                    child: Icon(
                      Icons.local_fire_department_rounded,
                      color: _statusColor(hydrant.status),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hydrant.code.trim().isNotEmpty
                              ? hydrant.code.trim()
                              : hydrant.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hydrant.name,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusBadge(status: hydrant.status),
                ],
              ),

              const SizedBox(height: 18),

              _SheetInfoRow(
                icon: Icons.location_on_outlined,
                label: 'Địa chỉ',
                value: _displayValue(hydrant.address),
              ),

              _SheetInfoRow(
                icon: Icons.location_city_outlined,
                label: 'Khu phố',
                value: _displayValue(hydrant.quarter),
              ),

              _SheetInfoRow(
                icon: Icons.my_location_rounded,
                label: 'Tọa độ',
                value: hydrant.coordinateText,
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openDirections(hydrant),
                      icon: const Icon(Icons.directions_rounded),
                      label: const Text('Chỉ đường'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                HydrantDetailScreen(hydrant: hydrant),
                          ),
                        );
                      },
                      icon: const Icon(Icons.info_outline_rounded),
                      label: const Text('Chi tiết'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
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

  Future<void> _openDirections(Hydrant hydrant) async {
    try {
      final opened = await launchUrl(
        Uri.parse(hydrant.directionsUrl),
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        _showMessage('Không thể mở Google Maps.');
      }
    } catch (_) {
      _showMessage('Không thể mở Google Maps.');
    }
  }

  String _displayValue(String value) {
    final text = value.trim();
    return text.isEmpty ? 'Chưa cập nhật' : text;
  }

  Color _statusColor(String status) {
    final value = status.toLowerCase();

    if (value.contains('hư') ||
        value.contains('hỏng') ||
        value.contains('không hoạt động')) {
      return Colors.red;
    }

    if (value.contains('kiểm') ||
        value.contains('bảo trì') ||
        value.contains('chưa')) {
      return Colors.orange;
    }

    if (value.contains('tốt') ||
        value.contains('bình thường') ||
        value.contains('hoạt động')) {
      return Colors.green;
    }

    return Colors.blue;
  }
}

class _MapSummaryCard extends StatelessWidget {
  final int visibleCount;
  final int totalCount;

  const _MapSummaryCard({required this.visibleCount, required this.totalCount});

  @override
  Widget build(BuildContext context) {
    final missingCount = totalCount - visibleCount;

    return Card(
      elevation: 3,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.map_rounded, color: Color(0xFF1976D2)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                missingCount > 0
                    ? '$visibleCount / $totalCount trụ có tọa độ'
                    : '$totalCount trụ nước Phường Linh Xuân',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final text = status.trim().isEmpty ? 'Chưa cập nhật' : status.trim();

    final color = _color(text);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Color _color(String status) {
    final value = status.toLowerCase();

    if (value.contains('hư') ||
        value.contains('hỏng') ||
        value.contains('không hoạt động')) {
      return Colors.red;
    }

    if (value.contains('kiểm') ||
        value.contains('bảo trì') ||
        value.contains('chưa')) {
      return Colors.orange;
    }

    if (value.contains('tốt') ||
        value.contains('bình thường') ||
        value.contains('hoạt động')) {
      return Colors.green;
    }

    return Colors.blue;
  }
}

class _SheetInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SheetInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final missing = value == 'Chưa cập nhật';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.black45),
          const SizedBox(width: 10),
          SizedBox(
            width: 70,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: missing ? Colors.black38 : Colors.black87,
              ),
            ),
          ),
        ],
      ),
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
  final Future<void> Function() onRetry;

  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.map_outlined, size: 64, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text(
              'Không thể tải dữ liệu bản đồ',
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
