import 'package:flutter/material.dart';

import '../../../search/presentation/screens/search_screen.dart';
import '../../../map/presentation/screens/hydrant_map_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 720;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1976D2), Color(0xFF0D47A1)],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/logo_linh_xuan.png',
                      height: 86,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Xin chào 👋', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  const Text(
                    'Phường Linh Xuân',
                    style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Linh Xuan Smart Map', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 14),
                  const Text(
                    'Tra cứu nhanh • Bản đồ trụ nước • Hỗ trợ người dân',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Color(0xFF1976D2)),
                    SizedBox(width: 12),
                    Expanded(child: Text('Bạn cần tìm gì hôm nay?', style: TextStyle(color: Colors.black54))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            GridView.count(
              crossAxisCount: isWide ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: isWide ? 1.55 : 1.18,
              children: [
                _ActionCard(
                  icon: Icons.search,
                  title: 'Tra cứu',
                  subtitle: 'Tìm trụ nước',
                  color: const Color(0xFF1976D2),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
                ),
                _ActionCard(
                  icon: Icons.map,
                  title: 'Bản đồ',
                  subtitle: '163 trụ nước',
                  color: const Color(0xFF2E7D32),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HydrantMapScreen())),
                ),
                _ActionCard(
                  icon: Icons.campaign,
                  title: 'Phản ánh',
                  subtitle: 'Sắp phát triển',
                  color: const Color(0xFFD32F2F),
                  onTap: () {},
                ),
                _ActionCard(
                  icon: Icons.phone,
                  title: 'Liên hệ',
                  subtitle: 'Số điện thoại',
                  color: const Color(0xFFF9A825),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Thông báo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('Dữ liệu 163 trụ nước đã được tích hợp từ Excel master.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                backgroundColor: color.withAlpha(25),
                radius: 23,
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}