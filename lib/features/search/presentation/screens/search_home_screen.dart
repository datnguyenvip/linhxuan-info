import 'package:flutter/material.dart';

import '../../../hydrant/presentation/screens/hydrant_list_screen.dart';
import '../../../quarter/presentation/screens/quarter_list_screen.dart';
import '../../../cskv/presentation/screens/cskv_list_screen.dart';
import '../../../government/presentation/screens/government_place_list_screen.dart';

class SearchHomeScreen extends StatelessWidget {
  const SearchHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tra cứu dữ liệu'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Tra cứu dữ liệu',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Chọn nhóm dữ liệu bạn muốn tra cứu.',
            style: TextStyle(color: Colors.black54, fontSize: 15),
          ),
          const SizedBox(height: 14),
          const Text(
            '4 danh mục khả dụng • 2 danh mục đang phát triển',
            style: TextStyle(color: Colors.black45, fontSize: 13),
          ),
          const SizedBox(height: 20),

          _CategoryCard(
            icon: Icons.local_fire_department_rounded,
            color: const Color(0xFFD32F2F),
            title: 'Trụ nước',
            subtitle: 'Danh sách trụ nước',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HydrantListScreen()),
              );
            },
          ),
          const SizedBox(height: 14),

          _CategoryCard(
            icon: Icons.location_city_rounded,
            color: const Color(0xFF3949AB),
            title: 'Khu phố',
            subtitle: 'Danh sách khu phố',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const QuarterListScreen()),
              );
            },
          ),
          const SizedBox(height: 14),

          _CategoryCard(
            icon: Icons.badge_rounded,
            color: const Color(0xFF2E7D32),
            title: 'CSKV',
            subtitle: 'Danh sách CSKV',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CskvListScreen()),
              );
            },
          ),
          const SizedBox(height: 14),

          _CategoryCard(
            icon: Icons.account_balance_rounded,
            color: const Color(0xFF1565C0),
            title: 'Cơ quan nhà nước',
            subtitle: 'Danh sách cơ quan',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const GovernmentPlaceListScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          const _CategoryCard(
            icon: Icons.temple_buddhist_rounded,
            color: Color(0xFFF57C00),
            title: 'Cơ sở tín ngưỡng',
            subtitle: 'Đang phát triển',
            enabled: false,
          ),
          const SizedBox(height: 14),

          const _CategoryCard(
            icon: Icons.storefront_rounded,
            color: Colors.blueGrey,
            title: 'Cơ sở kinh doanh',
            subtitle: 'Đang phát triển',
            enabled: false,
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool enabled;

  const _CategoryCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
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
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: enabled ? color : color.withValues(alpha: 0.7),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: enabled ? Colors.black87 : Colors.black45,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: enabled ? Colors.black54 : Colors.black38,
                        ),
                      ),
                    ],
                  ),
                ),
                if (enabled)
                  const Icon(Icons.chevron_right_rounded, color: Colors.black38)
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Sắp có',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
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
