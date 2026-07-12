import 'package:flutter/material.dart';

class DashboardNotice extends StatelessWidget {
  const DashboardNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(Icons.notifications_active, color: Colors.orange),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Thông báo hôm nay',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 4),
                  Text('Dữ liệu thông báo sẽ được bổ sung ở phiên bản sau.'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
