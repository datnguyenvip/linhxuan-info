import 'package:flutter/material.dart';

import '../../../cskv/presentation/screens/cskv_list_screen.dart';
import '../../../government/presentation/screens/government_place_list_screen.dart';
import '../../../hydrant/presentation/screens/hydrant_list_screen.dart';
import '../../../quarter/presentation/screens/quarter_list_screen.dart';

class SearchHomeScreen extends StatelessWidget {
  const SearchHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tra cứu'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Chọn dữ liệu cần tra cứu',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tra cứu nhanh thông tin địa bàn.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 24),
          _CategoryCard(
            icon: Icons.local_fire_department,
            color: const Color(0xFFD32F2F),
            title: 'Trụ nước',
            subtitle: '163 đối tượng',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => HydrantListScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _CategoryCard(
            icon: Icons.location_city,
            color: const Color(0xFF3949AB),
            title: 'Khu phố',
            subtitle: '18 khu phố',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QuarterListScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _CategoryCard(
            icon: Icons.badge,
            color: const Color(0xFF2E7D32),
            title: 'CSKV',
            subtitle: 'Danh sách CSKV',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CskvListScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _CategoryCard(
            icon: Icons.account_balance,
            color: const Color(0xFF1565C0),
            title: 'Cơ quan nhà nước',
            subtitle: 'Danh bạ & chỉ đường',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const GovernmentPlaceListScreen(),
              ),
            ),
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
  final VoidCallback onTap;

  const _CategoryCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withAlpha(30),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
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
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
