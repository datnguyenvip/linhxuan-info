import 'package:flutter/material.dart';

import '../../../../models/hydrant.dart';
import '../../../../services/hydrant_repository.dart';
import '../../../hydrant/presentation/screens/hydrant_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Hydrant> _results = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  Future<void> _search(String value) async {
    setState(() => _loading = true);
    final results = await HydrantRepository.search(value);
    if (!mounted) return;
    setState(() {
      _results = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tra cứu')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            onChanged: _search,
            decoration: InputDecoration(
              hintText: 'Nhập mã trụ, khu phố, tình trạng...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  _search('');
                },
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['TN-001', 'KP8', 'hư hỏng', 'bình thường'].map((q) {
              return ActionChip(
                label: Text(q),
                onPressed: () {
                  _controller.text = q;
                  _search(q);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Text('Kết quả (${_results.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (_loading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
          if (!_loading && _results.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('Không tìm thấy kết quả.'))),
          ..._results.map((hydrant) => _HydrantTile(hydrant: hydrant)),
        ],
      ),
    );
  }
}

class _HydrantTile extends StatelessWidget {
  final Hydrant hydrant;

  const _HydrantTile({required this.hydrant});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _statusColor(hydrant.status).withAlpha(25),
          child: Icon(Icons.water_drop, color: _statusColor(hydrant.status)),
        ),
        title: Text(hydrant.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${hydrant.address}, ${hydrant.quarter}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HydrantDetailScreen(hydrant: hydrant))),
      ),
    );
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('hư')) return Colors.red;
    if (s.contains('kiểm')) return Colors.orange;
    return Colors.blue;
  }
}
