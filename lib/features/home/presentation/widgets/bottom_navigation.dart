import 'package:flutter/material.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: 0,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'Trang chủ'),
        NavigationDestination(icon: Icon(Icons.search), label: 'Tra cứu'),
        NavigationDestination(icon: Icon(Icons.campaign), label: 'Phản ánh'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Cá nhân'),
      ],
    );
  }
}
