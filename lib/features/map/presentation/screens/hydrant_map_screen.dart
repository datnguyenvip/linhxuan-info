import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';

import '../../../../models/hydrant.dart';
import '../../../../services/hydrant_repository.dart';
import '../../../hydrant/presentation/screens/hydrant_detail_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class HydrantMapScreen extends StatelessWidget {
  const HydrantMapScreen({super.key});

  static const LatLng _linhXuanCenter = LatLng(10.8725, 106.7680);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bản đồ trụ nước')),
      body: FutureBuilder<List<Hydrant>>(
        future: HydrantRepository.getAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final hydrants = snapshot.data ?? const <Hydrant>[];

          final markers = hydrants.map((hydrant) {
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
                      BoxShadow(color: Colors.black26, blurRadius: 6),
                    ],
                  ),
                  child: const Icon(
                    Icons.local_fire_department,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            );
          }).toList();

          return Stack(
            children: [
              FlutterMap(
                options: const MapOptions(
                  initialCenter: _linhXuanCenter,
                  initialZoom: 14.2,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.linhxuan.smartmap',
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
                              BoxShadow(color: Colors.black26, blurRadius: 6),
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
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.map, color: Color(0xFF1976D2)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${hydrants.length} trụ nước Phường Linh Xuân',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showHydrantSheet(BuildContext context, Hydrant hydrant) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _statusColor(hydrant.status).withAlpha(25),
                    child: Icon(
                      Icons.local_fire_department,
                      color: _statusColor(hydrant.status),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hydrant.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hydrant.address,
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Tình trạng: ${hydrant.status}'),
              Text('Khu phố: ${hydrant.quarter}'),
              Text('Tọa độ: ${hydrant.coordinateText}'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.directions),
                      label: const Text('Chỉ đường'),
                      onPressed: () => _openDirections(hydrant),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.info_outline),
                      label: const Text('Chi tiết'),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                HydrantDetailScreen(hydrant: hydrant),
                          ),
                        );
                      },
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
    final uri = Uri.parse(hydrant.directionsUrl);

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('hư')) return Colors.red;
    if (s.contains('kiểm')) return Colors.orange;
    return Colors.blue;
  }
}
