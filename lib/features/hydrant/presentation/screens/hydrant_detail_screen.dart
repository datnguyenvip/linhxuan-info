import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/hydrant.dart';

class HydrantDetailScreen extends StatelessWidget {
  final Hydrant hydrant;

  const HydrantDetailScreen({super.key, required this.hydrant});

  Future<void> _openDirections() async {
    final uri = Uri.parse(hydrant.directionsUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openGoogleMaps() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${hydrant.latitude},${hydrant.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = hydrant.photos.isNotEmpty
        ? hydrant.photos.first
        : 'assets/images/logo_linh_xuan.png';

    return Scaffold(
      appBar: AppBar(title: Text(hydrant.code)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Image.asset(
              imagePath,
              height: 210,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  Image.asset('assets/images/logo_linh_xuan.png', height: 210),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${hydrant.code} - ${hydrant.name.replaceFirst('${hydrant.code} - ', '')}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusBadge(status: hydrant.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hydrant.address,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 16),
                  _InfoRow(icon: Icons.apartment, label: 'Khu phố', value: hydrant.quarter),
                  _InfoRow(icon: Icons.construction, label: 'Loại trụ', value: hydrant.type),
                  _InfoRow(icon: Icons.flag, label: 'Mức ưu tiên', value: hydrant.priority),
                  _InfoRow(icon: Icons.check_circle, label: 'Tình trạng', value: hydrant.status),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _InfoRow(icon: Icons.business, label: 'Đơn vị quản lý', value: hydrant.managementUnit),
                  _InfoRow(icon: Icons.person, label: 'Người phụ trách', value: hydrant.personInCharge),
                  _InfoRow(icon: Icons.phone, label: 'SĐT phụ trách', value: hydrant.phone),
                  _InfoRow(icon: Icons.my_location, label: 'Tọa độ', value: hydrant.coordinateText),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _openDirections,
                  icon: const Icon(Icons.directions),
                  label: const Text('Chỉ đường'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _openGoogleMaps,
                  icon: const Icon(Icons.map),
                  label: const Text('Google Maps'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ghi chú', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(hydrant.note),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('hư')) return Colors.red;
    if (s.contains('kiểm')) return Colors.orange;
    return Colors.blue;
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1976D2), size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.black54))),
          Flexible(
            child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}