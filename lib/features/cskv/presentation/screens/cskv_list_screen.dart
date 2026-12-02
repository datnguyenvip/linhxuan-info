import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/quarter.dart';
import '../../../../services/quarter_service.dart';
import '../../../info/presentation/widgets/government_disclaimer_banner.dart';

class CskvListScreen extends StatefulWidget {
  const CskvListScreen({super.key});

  @override
  State<CskvListScreen> createState() => _CskvListScreenState();
}

class _CskvListScreenState extends State<CskvListScreen> {
  final _searchController = TextEditingController();
  late Future<List<Quarter>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = QuarterService().loadQuarters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _normalize(String value) {
    var text = value.toLowerCase().trim();

    const from =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const to =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

    for (var i = 0; i < from.length; i++) {
      text = text.replaceAll(from[i], to[i]);
    }

    // Cho phep go linh hoat: "KP1", "kp 1", "KP-1", "khu pho 1"...
    text = text.replaceAll(RegExp(r'[^a-z0-9]+'), ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  String _compact(String value) => _normalize(value).replaceAll(' ', '');

  String _quarterNumber(Quarter quarter) {
    final source = '${quarter.id} ${quarter.name}';
    final match = RegExp(r'\d+').firstMatch(source);
    if (match == null) return '';
    final parsed = int.tryParse(match.group(0)!);
    return parsed?.toString() ?? match.group(0)!;
  }

  bool _matches(Quarter quarter, QuarterOfficer officer, String query) {
    if (query.trim().isEmpty) return true;

    final q = _normalize(query);
    final qc = _compact(query);
    final number = _quarterNumber(quarter);

    final searchable = <String>[
      officer.name,
      officer.phone,
      quarter.name,
      quarter.id,
      if (number.isNotEmpty) 'kp $number',
      if (number.isNotEmpty) 'kp$number',
      if (number.isNotEmpty) 'khu pho $number',
      if (number.isNotEmpty) 'khupho$number',
    ];

    return searchable.any((value) {
      final normalized = _normalize(value);
      final compact = _compact(value);
      return normalized.contains(q) || compact.contains(qc);
    });
  }

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (!await launchUrl(uri) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể mở ứng dụng gọi điện.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CSKV'), centerTitle: true),
      body: FutureBuilder<List<Quarter>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Không thể tải dữ liệu: ${snapshot.error}'));
          }

          final quarters = snapshot.data ?? const <Quarter>[];
          final visible = <MapEntry<Quarter, QuarterOfficer>>[];
          for (final quarter in quarters) {
            for (final officer in quarter.officers) {
              if (_matches(quarter, officer, _query)) {
                visible.add(MapEntry(quarter, officer));
              }
            }
          }

          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: GovernmentDisclaimerBanner(compact: true),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Tìm tên, SĐT, KP1, Khu phố 1...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${visible.length} CSKV',
                    style: const TextStyle(color: Colors.black54),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: visible.isEmpty
                    ? const Center(child: Text('Không tìm thấy CSKV phù hợp.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
                        itemCount: visible.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final quarter = visible[index].key;
                          final officer = visible[index].value;
                          return Card(
                            elevation: 0,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFF2E7D32)
                                    .withValues(alpha: 0.12),
                                child: const Icon(
                                  Icons.badge_rounded,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                              title: Text(
                                officer.name,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(quarter.name),
                                  if (officer.phone.isNotEmpty)
                                    Text(
                                      officer.phone,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                ],
                              ),
                              trailing: officer.phone.isEmpty
                                  ? null
                                  : IconButton.filledTonal(
                                      tooltip: 'Gọi ${officer.name}',
                                      onPressed: () => _call(officer.phone),
                                      icon: const Icon(Icons.call_rounded),
                                    ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
