import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/hydrant.dart';
import '../../../../services/quarter_service.dart';
import '../../../quarter/presentation/screens/quarter_detail_screen.dart';

class HydrantDetailScreen extends StatelessWidget {
  final Hydrant hydrant;

  const HydrantDetailScreen({super.key, required this.hydrant});

  Future<void> _openDirections(BuildContext context) async {
    final appUri = Uri.parse(
      'google.navigation:q=${hydrant.latitude},${hydrant.longitude}',
    );

    try {
      final openedInApp = await launchUrl(
        appUri,
        mode: LaunchMode.externalApplication,
      );

      if (openedInApp) return;
    } catch (_) {
      // Chuyển sang đường dẫn web nếu thiết bị không hỗ trợ Google Maps.
    }

    final webUri = Uri.parse(hydrant.directionsUrl);
    final openedInBrowser = await launchUrl(
      webUri,
      mode: LaunchMode.externalApplication,
    );

    if (!openedInBrowser && context.mounted) {
      _showMessage(context, 'Không thể mở Google Maps.');
    }
  }

  Future<void> _openGoogleMaps(BuildContext context) async {
    final appUri = Uri.parse(
      'geo:${hydrant.latitude},${hydrant.longitude}'
      '?q=${hydrant.latitude},${hydrant.longitude}',
    );

    try {
      final openedInApp = await launchUrl(
        appUri,
        mode: LaunchMode.externalApplication,
      );

      if (openedInApp) return;
    } catch (_) {
      // Chuyển sang trình duyệt nếu thiết bị không có ứng dụng bản đồ.
    }

    final webUri = Uri.parse(hydrant.googleMapsUrl);
    final openedInBrowser = await launchUrl(
      webUri,
      mode: LaunchMode.externalApplication,
    );

    if (!openedInBrowser && context.mounted) {
      _showMessage(context, 'Không thể mở vị trí trên bản đồ.');
    }
  }

  Future<void> _openQuarterDetails(BuildContext context) async {
    try {
      final quarters = await QuarterService().loadQuarters();
      final hydrantQuarterNumber = _extractQuarterNumber(hydrant.quarter);
      final hydrantQuarter = hydrant.quarter.trim().toLowerCase();

      final matches = quarters.where((quarter) {
        final sameId = quarter.id.trim().toLowerCase() == hydrantQuarter;
        final sameName = quarter.name.trim().toLowerCase() == hydrantQuarter;
        final sameNumber =
            hydrantQuarterNumber.isNotEmpty &&
            _extractQuarterNumber(quarter.id) == hydrantQuarterNumber;

        return sameId || sameName || sameNumber;
      }).toList();

      if (!context.mounted) return;

      if (matches.isEmpty) {
        _showMessage(
          context,
          hydrant.quarter.trim().isEmpty
              ? 'Trụ nước chưa có thông tin khu phố.'
              : 'Không tìm thấy dữ liệu ${hydrant.quarter}.',
        );
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => QuarterDetailScreen(quarter: matches.first),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      _showMessage(context, 'Không thể đọc dữ liệu khu phố.');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _extractQuarterNumber(String value) {
    final match = RegExp(r'\d+').firstMatch(value);
    if (match == null) return '';

    return int.tryParse(match.group(0) ?? '')?.toString() ?? '';
  }

  String _displayValue(String value, {String fallback = 'Chưa cập nhật'}) {
    final text = value.trim();

    if (text.isEmpty ||
        text.toLowerCase() == 'chưa cập nhật' ||
        text.toLowerCase() == 'không có ghi chú.') {
      return fallback;
    }

    return text;
  }

  String _displayTitle() {
    final code = hydrant.code.trim();
    final name = hydrant.name.trim();

    if (name.isEmpty) return code;
    if (code.isEmpty) return name;

    final prefix = '$code - ';

    if (name.toLowerCase().startsWith(prefix.toLowerCase())) {
      return '$code - ${name.substring(prefix.length)}';
    }

    if (name.toLowerCase() == code.toLowerCase()) {
      return code;
    }

    return '$code - $name';
  }

  bool get _hasValidCoordinates {
    return hydrant.latitude != 0 && hydrant.longitude != 0;
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = hydrant.photos.isNotEmpty
        ? hydrant.photos.first
        : 'assets/images/logo_linh_xuan.png';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          hydrant.code.trim().isEmpty ? 'Chi tiết trụ nước' : hydrant.code,
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _HydrantImage(imagePath: imagePath),
          const SizedBox(height: 16),

          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _displayTitle(),
                      style: const TextStyle(
                        fontSize: 22,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    _StatusBadge(status: hydrant.status),
                  ],
                ),
                const SizedBox(height: 12),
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
                        _displayValue(hydrant.address),
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 4),
                _InfoRow(
                  icon: Icons.construction_rounded,
                  label: 'Loại trụ',
                  value: hydrant.type,
                ),
                _InfoRow(
                  icon: Icons.flag_outlined,
                  label: 'Mức ưu tiên',
                  value: hydrant.priority,
                ),
                _InfoRow(
                  icon: Icons.verified_outlined,
                  label: 'Tình trạng',
                  value: hydrant.status,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          _QuarterCard(
            quarter: _displayValue(hydrant.quarter),
            enabled: hydrant.quarter.trim().isNotEmpty,
            onTap: () => _openQuarterDetails(context),
          ),

          const SizedBox(height: 16),

          _SectionCard(
            title: 'Thông tin quản lý',
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.business_outlined,
                  label: 'Đơn vị quản lý',
                  value: hydrant.managementUnit,
                ),
                _InfoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Người phụ trách',
                  value: hydrant.personInCharge,
                ),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Điện thoại',
                  value: hydrant.phone,
                ),
                _InfoRow(
                  icon: Icons.my_location_rounded,
                  label: 'Tọa độ',
                  value: _hasValidCoordinates ? hydrant.coordinateText : '',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          _MapActions(
            enabled: _hasValidCoordinates,
            onDirections: () => _openDirections(context),
            onOpenMap: () => _openGoogleMaps(context),
          ),

          const SizedBox(height: 16),

          _SectionCard(
            title: 'Ghi chú',
            child: Text(
              _displayValue(hydrant.note, fallback: 'Không có ghi chú.'),
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HydrantImage extends StatelessWidget {
  final String imagePath;

  const _HydrantImage({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      padding: const EdgeInsets.all(12),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          imagePath,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) {
            return Image.asset(
              'assets/images/logo_linh_xuan.png',
              fit: BoxFit.contain,
            );
          },
        ),
      ),
    );
  }
}

class _QuarterCard extends StatelessWidget {
  final String quarter;
  final bool enabled;
  final VoidCallback onTap;

  const _QuarterCard({
    required this.quarter,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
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
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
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
                      const Text(
                        'Khu phố',
                        style: TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        quarter,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: enabled ? Colors.black87 : Colors.black45,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        enabled
                            ? 'Chạm để xem thông tin khu phố'
                            : 'Chưa có dữ liệu liên kết',
                        style: TextStyle(
                          color: enabled
                              ? const Color(0xFF1976D2)
                              : Colors.black38,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  enabled
                      ? Icons.chevron_right_rounded
                      : Icons.link_off_rounded,
                  color: Colors.black38,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapActions extends StatelessWidget {
  final bool enabled;
  final VoidCallback onDirections;
  final VoidCallback onOpenMap;

  const _MapActions({
    required this.enabled,
    required this.onDirections,
    required this.onOpenMap,
  });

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
                'Trụ nước chưa có tọa độ để mở bản đồ.',
                style: TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: onDirections,
            icon: const Icon(Icons.directions_rounded),
            label: const Text('Chỉ đường'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onOpenMap,
            icon: const Icon(Icons.map_outlined),
            label: const Text('Bản đồ'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String? title;
  final Widget child;

  const _SectionCard({this.title, required this.child});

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
          if (title != null) ...[
            Text(
              title!,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
          ],
          child,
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
    final displayStatus = status.trim().isEmpty
        ? 'Chưa cập nhật'
        : status.trim();

    final color = _statusColor(displayStatus);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        displayStatus,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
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
        value.contains('hoạt động') ||
        value.contains('bình thường')) {
      return Colors.green;
    }

    return Colors.blueGrey;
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
    final displayValue = value.trim().isEmpty ? 'Chưa cập nhật' : value.trim();

    final missing = displayValue.toLowerCase() == 'chưa cập nhật';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF1976D2), size: 21),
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
              displayValue,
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
