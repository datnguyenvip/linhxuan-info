import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/quarter.dart';
import '../../../../models/ward_info.dart';
import '../../../../services/quarter_boundary_service.dart';
import '../../../../services/quarter_service.dart';
import 'quarter_detail_screen.dart';

class QuarterMapScreen extends StatefulWidget {
  final Quarter? initialQuarter;
  final int? initialQuarterNumber;

  const QuarterMapScreen({
    super.key,
    this.initialQuarter,
    this.initialQuarterNumber,
  });

  @override
  State<QuarterMapScreen> createState() => _QuarterMapScreenState();
}

class _QuarterMapScreenState extends State<QuarterMapScreen> {
  final MapController _mapController = MapController();
  final QuarterService _quarterService = QuarterService();

  late Future<_QuarterMapData> _dataFuture;
  int? _selectedNumber;
  bool _satelliteMode = false;

  @override
  void initState() {
    super.initState();
    _selectedNumber = widget.initialQuarterNumber ??
        (widget.initialQuarter == null
            ? null
            : QuarterBoundaryService.extractQuarterNumber(
                '${widget.initialQuarter!.id} ${widget.initialQuarter!.name}',
              ));
    _dataFuture = _loadData();
  }

  Future<_QuarterMapData> _loadData() async {
    final results = await Future.wait<dynamic>([
      QuarterBoundaryService.loadAll(),
      _quarterService.loadQuarters().catchError((_) => <Quarter>[]),
    ]);
    final boundaries = results[0] as List<QuarterBoundary>;
    final quarters = results[1] as List<Quarter>;
    final quarterByNumber = <int, Quarter>{};
    for (final q in quarters) {
      final number = QuarterBoundaryService.extractQuarterNumber(
        '${q.id} ${q.name}',
      );
      if (number != null) {
        quarterByNumber[number] = q;
      }
    }
    if (widget.initialQuarter != null) {
      final num = QuarterBoundaryService.extractQuarterNumber(
        '${widget.initialQuarter!.id} ${widget.initialQuarter!.name}',
      );
      if (num != null) {
        quarterByNumber[num] = widget.initialQuarter!;
      }
    }
    return _QuarterMapData(
      boundaries: boundaries,
      quarterByNumber: quarterByNumber,
    );
  }

  void _fitToBoundary(QuarterBoundary boundary) {
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: boundary.bounds,
        padding: const EdgeInsets.fromLTRB(36, 92, 36, 220),
      ),
    );
  }

  void _fitToAll(List<QuarterBoundary> boundaries) {
    final bounds = QuarterBoundaryService.computeCombinedBounds(boundaries);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.fromLTRB(28, 92, 28, 120),
      ),
    );
  }

  Future<void> _openExternalUrl(String url, String errorMessage) async {
    try {
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        _showMessage(errorMessage);
      }
    } catch (_) {
      if (mounted) _showMessage(errorMessage);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedNumber == null
              ? 'Bản đồ 18 Khu phố'
              : 'Bản đồ Khu phố $_selectedNumber',
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: _satelliteMode ? 'Bản đồ đường phố' : 'Bản đồ vệ tinh',
            onPressed: () => setState(() => _satelliteMode = !_satelliteMode),
            icon: Icon(
              _satelliteMode ? Icons.map_rounded : Icons.satellite_alt_rounded,
            ),
          ),
        ],
      ),
      body: FutureBuilder<_QuarterMapData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.map_outlined,
                      size: 64,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Không thể tải dữ liệu ranh giới khu phố.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => setState(() => _dataFuture = _loadData()),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;
          final boundaries = data.boundaries;
          final selectedBoundary = _selectedNumber == null
              ? null
              : boundaries.cast<QuarterBoundary?>().firstWhere(
                    (b) => b?.number == _selectedNumber,
                    orElse: () => null,
                  );
          final selectedQuarter = _selectedNumber == null
              ? null
              : data.quarterByNumber[_selectedNumber!];

          final initialFit = selectedBoundary != null
              ? CameraFit.bounds(
                  bounds: selectedBoundary.bounds,
                  padding: const EdgeInsets.fromLTRB(36, 92, 36, 220),
                )
              : CameraFit.bounds(
                  bounds: QuarterBoundaryService.computeCombinedBounds(
                    boundaries,
                  ),
                  padding: const EdgeInsets.fromLTRB(28, 92, 28, 120),
                );

          final polygons = boundaries.map((boundary) {
            final isSelected = boundary.number == _selectedNumber;
            return Polygon(
              points: boundary.polygon,
              color: isSelected
                  ? const Color(0xFF1976D2).withValues(alpha: 0.30)
                  : const Color(0xFF3949AB).withValues(alpha: 0.09),
              borderColor: isSelected
                  ? const Color(0xFF0D47A1)
                  : const Color(0xFF3949AB).withValues(alpha: 0.72),
              borderStrokeWidth: isSelected ? 3.2 : 1.5,
            );
          }).toList(growable: false);

          final markers = boundaries.map((boundary) {
            final isSelected = boundary.number == _selectedNumber;
            return Marker(
              point: boundary.center,
              width: isSelected ? 88 : 54,
              height: isSelected ? 34 : 26,
              child: GestureDetector(
                onTap: () {
                  setState(() => _selectedNumber = boundary.number);
                  _fitToBoundary(boundary);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF0D47A1)
                        : Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF3949AB),
                      width: isSelected ? 2 : 1.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x28000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    isSelected ? 'KP ${boundary.number}' : '${boundary.number}',
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF1A237E),
                      fontSize: isSelected ? 13 : 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            );
          }).toList(growable: false);

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCameraFit: initialFit,
                  minZoom: 11.5,
                  maxZoom: 19,
                  onTap: (_, tappedLatLng) {
                    QuarterBoundary? matched;
                    for (final b in boundaries) {
                      if (b.containsPoint(tappedLatLng)) {
                        matched = b;
                        break;
                      }
                    }
                    if (matched != null) {
                      setState(() => _selectedNumber = matched!.number);
                      _fitToBoundary(matched);
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: _satelliteMode
                        ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                        : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'vn.dodacdat.linhxuansmartmap',
                  ),
                  PolygonLayer(polygons: polygons),
                  MarkerLayer(markers: markers),
                ],
              ),

              // Thanh thông tin & thao tác nhanh phía trên
              Positioned(
                left: 12,
                right: 12,
                top: 12,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(18),
                  elevation: 3,
                  shadowColor: Colors.black26,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.layers_rounded,
                          color: Color(0xFF1976D2),
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            selectedBoundary == null
                                ? 'Chạm vào một khu phố để xem ranh giới'
                                : '${selectedBoundary.name} (${selectedBoundary.id}) • Chạm khu phố khác để chuyển',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            setState(() => _selectedNumber = null);
                            _fitToAll(boundaries);
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('Toàn phường'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Nút mở Google My Maps & căn giữa
              Positioned(
                right: 14,
                bottom: selectedBoundary != null ? 216 : 24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'open_google_my_maps',
                      tooltip: 'Mở bản đồ trên Google My Maps',
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1976D2),
                      onPressed: () => _openExternalUrl(
                        QuarterBoundaryService.googleMyMapsViewerUrl(
                          center: selectedBoundary?.center,
                          zoom: selectedBoundary == null ? 14 : 16,
                        ),
                        'Không thể mở Google My Maps.',
                      ),
                      child: const Icon(Icons.open_in_new_rounded),
                    ),
                    const SizedBox(height: 10),
                    FloatingActionButton.small(
                      heroTag: 'focus_selected_quarter',
                      tooltip: selectedBoundary == null
                          ? 'Xem toàn phường Linh Xuân'
                          : 'Căn giữa ${selectedBoundary.name}',
                      onPressed: () {
                        if (selectedBoundary != null) {
                          _fitToBoundary(selectedBoundary);
                        } else {
                          _fitToAll(boundaries);
                        }
                      },
                      child: const Icon(Icons.center_focus_strong_rounded),
                    ),
                  ],
                ),
              ),

              // Thẻ thông tin khu phố đang chọn ở phía dưới
              if (selectedBoundary != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 14,
                  child: SafeArea(
                    top: false,
                    child: _SelectedQuarterBottomCard(
                      boundary: selectedBoundary,
                      quarter: selectedQuarter,
                      merger: WardInfoData.findByNewNumber(
                        selectedBoundary.number,
                      ),
                      onOpenDetails: selectedQuarter == null
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => QuarterDetailScreen(
                                    quarter: selectedQuarter,
                                  ),
                                ),
                              );
                            },
                      onOpenDirections: () {
                        final lat = selectedQuarter != null &&
                                selectedQuarter.latitude != 0
                            ? selectedQuarter.latitude
                            : selectedBoundary.center.latitude;
                        final lng = selectedQuarter != null &&
                                selectedQuarter.longitude != 0
                            ? selectedQuarter.longitude
                            : selectedBoundary.center.longitude;
                        _openExternalUrl(
                          'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
                          'Không thể mở Google Maps.',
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

class _QuarterMapData {
  final List<QuarterBoundary> boundaries;
  final Map<int, Quarter> quarterByNumber;

  const _QuarterMapData({
    required this.boundaries,
    required this.quarterByNumber,
  });
}

class _SelectedQuarterBottomCard extends StatelessWidget {
  final QuarterBoundary boundary;
  final Quarter? quarter;
  final QuarterMergerInfo? merger;
  final VoidCallback? onOpenDetails;
  final VoidCallback onOpenDirections;

  const _SelectedQuarterBottomCard({
    required this.boundary,
    required this.quarter,
    required this.merger,
    required this.onOpenDetails,
    required this.onOpenDirections,
  });

  @override
  Widget build(BuildContext context) {
    final areaText = quarter != null && quarter!.areaHa > 0
        ? '${quarter!.areaHa.toStringAsFixed(2)} ha'
        : null;
    final householdsText = quarter != null && quarter!.households > 0
        ? '${quarter!.households} hộ'
        : null;
    final leaderText = quarter != null && quarter!.leader.trim().isNotEmpty
        ? quarter!.leader.trim()
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EAF6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  boundary.id,
                  style: const TextStyle(
                    color: Color(0xFF3949AB),
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  boundary.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (merger != null) ...[
            const SizedBox(height: 6),
            Text(
              'Sáp nhập từ ${merger!.oldQuartersSentence}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF1565C0),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ],
          if (areaText != null || householdsText != null || leaderText != null) ...[
            const SizedBox(height: 6),
            Text(
              [
                ?areaText,
                ?householdsText,
                if (leaderText != null) 'Trưởng KP: $leaderText',
              ].join(' • '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (onOpenDetails != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onOpenDetails,
                    icon: const Icon(Icons.info_outline_rounded, size: 19),
                    label: const Text('Thông tin'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: onOpenDirections,
                  icon: const Icon(Icons.directions_rounded, size: 19),
                  label: const Text('Chỉ đường'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
