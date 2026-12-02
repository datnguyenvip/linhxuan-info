import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/government_place.dart';
import '../../../../services/firestore_data_service.dart';
import '../../../info/presentation/widgets/government_disclaimer_banner.dart';

class GovernmentPlaceListScreen extends StatefulWidget {
  const GovernmentPlaceListScreen({super.key});

  @override
  State<GovernmentPlaceListScreen> createState() => _GovernmentPlaceListScreenState();
}

class _GovernmentPlaceListScreenState extends State<GovernmentPlaceListScreen> {
  late Future<List<GovernmentPlace>> _future;

  @override
  void initState() {
    super.initState();
    _future = FirestoreDataService.loadGovernmentPlaces();
  }

  Future<void> _refresh() async {
    setState(() => _future = FirestoreDataService.loadGovernmentPlaces());
    await _future;
  }

  Future<void> _openDirections(BuildContext context, GovernmentPlace place) async {
    final appUri = Uri.parse(
      'google.navigation:q=${place.latitude},${place.longitude}',
    );

    try {
      final opened = await launchUrl(appUri, mode: LaunchMode.externalApplication);
      if (opened) return;
    } catch (_) {}

    final webUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination='
      '${place.latitude},${place.longitude}',
    );
    final opened = await launchUrl(webUri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      _showMessage(context, 'Không thể mở Google Maps.');
    }
  }

  Future<void> _openMap(BuildContext context, GovernmentPlace place) async {
    final appUri = Uri.parse(
      'geo:${place.latitude},${place.longitude}?q=${place.latitude},${place.longitude}',
    );
    try {
      final opened = await launchUrl(appUri, mode: LaunchMode.externalApplication);
      if (opened) return;
    } catch (_) {}

    final webUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query='
      '${place.latitude},${place.longitude}',
    );
    final opened = await launchUrl(webUri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      _showMessage(context, 'Không thể mở bản đồ.');
    }
  }

  Future<void> _call(BuildContext context, String phone) async {
    final opened = await launchUrl(
      Uri(scheme: 'tel', path: phone),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      _showMessage(context, 'Không thể mở trình gọi điện.');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cơ quan nhà nước'), centerTitle: true),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<GovernmentPlace>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 180),
                  Center(child: Text('Không thể tải dữ liệu: ${snapshot.error}')),
                ],
              );
            }
            final places = snapshot.data ?? const <GovernmentPlace>[];
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: places.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const GovernmentDisclaimerBanner(compact: true);
                }
                final place = places[index - 1];
                return Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xFFE3F2FD),
                              child: Icon(Icons.account_balance_rounded, color: Color(0xFF1565C0)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    place.name,
                                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(place.address, style: const TextStyle(color: Colors.black54)),
                                  if (place.phone.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(place.phone, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: () => _openDirections(context, place),
                              icon: const Icon(Icons.directions_rounded),
                              label: const Text('Chỉ đường'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _openMap(context, place),
                              icon: const Icon(Icons.map_outlined),
                              label: const Text('Xem bản đồ'),
                            ),
                            if (place.phone.isNotEmpty)
                              OutlinedButton.icon(
                                onPressed: () => _call(context, place.phone),
                                icon: const Icon(Icons.call_rounded),
                                label: const Text('Gọi'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
