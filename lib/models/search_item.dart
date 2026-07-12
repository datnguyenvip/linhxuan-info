import 'hydrant.dart';

enum SearchItemType { hydrant, government, police, school, health }

class SearchItem {
  final String id;
  final SearchItemType type;
  final String title;
  final String subtitle;
  final String keywords;
  final Hydrant? hydrant;

  const SearchItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.keywords,
    this.hydrant,
  });

  String get typeLabel {
    switch (type) {
      case SearchItemType.hydrant:
        return 'Trụ nước';
      case SearchItemType.government:
        return 'Cơ quan';
      case SearchItemType.police:
        return 'Công an';
      case SearchItemType.school:
        return 'Trường học';
      case SearchItemType.health:
        return 'Y tế';
    }
  }
}
