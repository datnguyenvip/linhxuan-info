import 'package:flutter/material.dart';

import '../../../../design_system/tokens/lx_colors.dart';
import '../../../../features/info/presentation/screens/information_screen.dart';
import '../../../../features/map/presentation/screens/hydrant_map_screen.dart';
import '../../../../features/quarter/presentation/screens/quarter_list_screen.dart';
import '../../../../features/search/presentation/screens/search_screen.dart';

class DashboardActions extends StatelessWidget {
  const DashboardActions({super.key});

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 700;

    return GridView.count(
      crossAxisCount: isWideScreen ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: isWideScreen ? 1.35 : 0.95,
      children: [
        _ActionCard(
          icon: Icons.search_rounded,
          title: 'Tra cứu',
          subtitle: 'Tra cứu dữ liệu',
          color: LXColors.primary,
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SearchScreen()));
          },
        ),
        _ActionCard(
          icon: Icons.map_rounded,
          title: 'Bản đồ',
          subtitle: '163 trụ nước',
          color: LXColors.success,
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const HydrantMapScreen()));
          },
        ),
        _ActionCard(
          icon: Icons.location_city_rounded,
          title: 'Khu phố',
          subtitle: '18 khu phố',
          color: LXColors.red,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const QuarterListScreen()),
            );
          },
        ),
        _ActionCard(
          icon: Icons.info_outline_rounded,
          title: 'Thông tin',
          subtitle: 'Về ứng dụng',
          color: LXColors.warning,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InformationScreen()),
            );
          },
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
    final isEnabled = onTap != null;

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 30,
                    color: isEnabled ? color : color.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.52),
                    fontSize: 14,
                    height: 1.2,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
