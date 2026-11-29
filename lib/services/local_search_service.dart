import '../models/search_item.dart';
import 'hydrant_repository.dart';
import 'text_normalizer.dart';

class LocalSearchService {
  LocalSearchService._();

  static const List<SearchItem> _staticItems = [
    SearchItem(
      id: 'ubnd_linh_xuan',
      type: SearchItemType.government,
      title: 'UBND Phường Linh Xuân',
      subtitle: 'Cơ quan nhà nước',
      keywords: 'ubnd uy ban phuong linh xuan co quan nha nuoc',
    ),
    SearchItem(
      id: 'cong_an_linh_xuan',
      type: SearchItemType.police,
      title: 'Công an Phường Linh Xuân',
      subtitle: 'An ninh trật tự, hỗ trợ người dân',
      keywords: 'cong an phuong linh xuan an ninh trat tu',
    ),
    SearchItem(
      id: 'truong_hoc_linh_xuan',
      type: SearchItemType.school,
      title: 'Trường học trên địa bàn Linh Xuân',
      subtitle: 'Dữ liệu sẽ được bổ sung sau',
      keywords: 'truong hoc giao duc linh xuan',
    ),
  ];

  static Future<List<SearchItem>> search(String query) async {
    final hydrants = await HydrantRepository.search(query);
    final hydrantItems = hydrants.map((hydrant) {
      return SearchItem(
        id: hydrant.id,
        type: SearchItemType.hydrant,
        title:
            '${hydrant.code} - ${hydrant.name.replaceFirst('${hydrant.code} - ', '')}',
        subtitle: '${hydrant.address}, ${hydrant.quarter}',
        keywords: hydrant.searchText,
        hydrant: hydrant,
      );
    });

    final q = TextNormalizer.normalize(query);
    final staticMatches = q.isEmpty
        ? _staticItems
        : _staticItems.where((item) {
            final haystack = TextNormalizer.normalize(
              '${item.title} ${item.subtitle} ${item.keywords}',
            );
            return haystack.contains(q);
          });

    return [...staticMatches, ...hydrantItems].take(80).toList();
  }
}
