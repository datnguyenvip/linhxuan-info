import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../models/hydrant.dart';
import '../../../../services/hydrant_repository.dart';
import '../../../hydrant/presentation/screens/hydrant_detail_screen.dart';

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

          return Stack(
            children: [
              FlutterMap(
                options: const MapOptions(
                  initialCenter: _linhXuanCenter,
                  initialZoom: 14.2,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.linhxuan.smartmap',
                  ),
                  MarkerLayer(
                    markers: hydrants.map((hydrant) {
                      return Marker(
                        point: LatLng(hydrant.latitude, hydrant.longitude),
                        width: 44,
                        height: 44,
                        child: GestureDetector(
                          onTap: () => _showHydrantSheet(context, hydrant),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _statusColor(hydrant.status),
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
                            ),
                            child: const Icon(Icons.water_drop, color: Colors.white, size: 23),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              Positioned(
                left: 12,
                right: 12,
                top: 12,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    child: Icon(Icons.water_drop, color: _statusColor(hydrant.status)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(hydrant.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(hydrant.address, style: const TextStyle(color: Colors.black54)),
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
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Xem chi tiết'),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => HydrantDetailScreen(hydrant: hydrant)));
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('hư')) return Colors.red;
    if (s.contains('kiểm')) return Colors.orange;
    return Colors.blue;
  }
}
