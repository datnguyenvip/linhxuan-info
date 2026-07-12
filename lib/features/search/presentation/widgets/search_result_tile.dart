import 'package:flutter/material.dart';

import '../../../../models/search_item.dart';
import '../../../../design_system/tokens/lx_colors.dart';

class SearchResultTile extends StatelessWidget {
  final SearchItem item;
  final VoidCallback onTap;

  const SearchResultTile({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _colorForType(item.type);
    final icon = _iconForType(item.type);

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(item.subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.typeLabel,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  Color _colorForType(SearchItemType type) {
    switch (type) {
      case SearchItemType.hydrant:
        return LXColors.primary;
      case SearchItemType.government:
        return LXColors.primaryDark;
      case SearchItemType.police:
        return LXColors.success;
      case SearchItemType.school:
        return LXColors.warning;
      case SearchItemType.health:
        return LXColors.red;
    }
  }

  IconData _iconForType(SearchItemType type) {
    switch (type) {
      case SearchItemType.hydrant:
        return Icons.water_drop;
      case SearchItemType.government:
        return Icons.account_balance;
      case SearchItemType.police:
        return Icons.local_police;
      case SearchItemType.school:
        return Icons.school;
      case SearchItemType.health:
        return Icons.local_hospital;
    }
  }
}
