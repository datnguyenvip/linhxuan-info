import 'package:flutter/material.dart';

import '../../../../design_system/tokens/lx_colors.dart';
import '../../../../features/map/presentation/screens/hydrant_map_screen.dart';
import '../../../../features/search/presentation/screens/search_screen.dart';

class DashboardActions extends StatelessWidget {
  const DashboardActions({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: MediaQuery.of(context).size.width > 700 ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: MediaQuery.of(context).size.width > 700 ? 1.5 : 1.25,
      children: [
        _ActionCard(
          icon: Icons.search,
          title: 'Tra cứu',
          subtitle: 'Tìm trụ nước',
          color: LXColors.primary,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SearchScreen()),
          ),
        ),
        _ActionCard(
          icon: Icons.map,
          title: 'Bản đồ',
          subtitle: '163 trụ nước',
          color: LXColors.success,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const HydrantMapScreen()),
          ),
        ),
        const _ActionCard(
          icon: Icons.campaign,
          title: 'Phản ánh',
          subtitle: 'Gửi hiện trường',
          color: LXColors.red,
        ),
        const _ActionCard(
          icon: Icons.phone,
          title: 'Liên hệ',
          subtitle: 'Số điện thoại',
          color: LXColors.warning,
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
