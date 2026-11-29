import 'package:flutter/material.dart';
import 'package:linhxuan_smart_map/features/hydrant/presentation/screens/hydrant_detail_screen.dart';
import 'package:linhxuan_smart_map/models/hydrant.dart';

class HydrantBottomSheet extends StatelessWidget {
  final Hydrant hydrant;

  const HydrantBottomSheet({super.key, required this.hydrant});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _statusColor(
                    hydrant.status,
                  ).withValues(alpha: 0.14),
                  child: Icon(
                    Icons.water_drop,
                    color: _statusColor(hydrant.status),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${hydrant.code} - ${hydrant.name}',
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(
                  text: hydrant.status,
                  color: _statusColor(hydrant.status),
                ),
                _Chip(text: hydrant.quarter, color: Colors.blue),
                _Chip(text: hydrant.type, color: Colors.blueGrey),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.directions),
                    label: const Text('Chỉ đường'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HydrantDetailScreen(hydrant: hydrant),
                        ),
                      );
                    },
                    icon: const Icon(Icons.info_outline),
                    label: const Text('Chi tiết'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    final normalized = status.toLowerCase();
    if (normalized.contains('hư') ||
        normalized.contains('hong') ||
        normalized.contains('hỏng')) {
      return Colors.red;
    }
    if (normalized.contains('kiểm') || normalized.contains('kiem')) {
      return Colors.orange;
    }
    return Colors.green;
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;

  const _Chip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
