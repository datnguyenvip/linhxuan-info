import 'package:flutter/material.dart';

import '../../../../models/hydrant.dart';
import '../../../../services/hydrant_repository.dart';
import 'hydrant_detail_screen.dart';

class HydrantListScreen extends StatefulWidget {
  const HydrantListScreen({super.key});

  @override
  State<HydrantListScreen> createState() => _HydrantListScreenState();
}

class _HydrantListScreenState extends State<HydrantListScreen> {
  late Future<List<Hydrant>> _future;

  @override
  void initState() {
    super.initState();
    _future = HydrantRepository.getAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách trụ nước')),
      body: FutureBuilder<List<Hydrant>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final items = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.water_drop, color: Colors.blue),
                  title: Text(item.name),
                  subtitle: Text('${item.address} • ${item.quarter}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => HydrantDetailScreen(hydrant: item)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
