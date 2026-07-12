import 'package:flutter/material.dart';

import '../../../../features/search/presentation/screens/search_screen.dart';

class DashboardSearch extends StatelessWidget {
  const DashboardSearch({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SearchScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            Icon(Icons.search, color: Colors.blue),
            SizedBox(width: 12),
            Text(
              'Bạn cần tìm gì hôm nay?',
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
