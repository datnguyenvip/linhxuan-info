import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../models/government_place.dart';
import '../../../../services/firestore_data_service.dart';

class AdminGovernmentScreen extends StatelessWidget {
  const AdminGovernmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý cơ quan nhà nước')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const _GovernmentEditScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Thêm địa điểm'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirestoreDataService.db
            .collection(FirestoreDataService.governmentCollection)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Không thể tải dữ liệu: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs.toList()
            ..sort((a, b) => (a.data()['name'] ?? '').toString().compareTo((b.data()['name'] ?? '').toString()));
          if (docs.isEmpty) {
            return const Center(child: Text('Chưa có dữ liệu cơ quan trên Firebase.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final place = GovernmentPlace.fromMap(doc.id, doc.data());
              return Card(
                elevation: 0,
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.account_balance_rounded)),
                  title: Text(place.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text([
                    place.address,
                    if (place.phone.isNotEmpty) place.phone,
                  ].join('\n')),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => _GovernmentEditScreen(initial: place)),
                        );
                      } else if (value == 'delete') {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Xóa địa điểm?'),
                            content: Text(place.name),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
                              FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xóa')),
                            ],
                          ),
                        );
                        if (ok == true) {
                          await FirestoreDataService.deleteGovernmentPlace(place.id);
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Sửa')),
                      PopupMenuItem(value: 'delete', child: Text('Xóa')),
                    ],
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

class _GovernmentEditScreen extends StatefulWidget {
  final GovernmentPlace? initial;

  const _GovernmentEditScreen({this.initial});

  @override
  State<_GovernmentEditScreen> createState() => _GovernmentEditScreenState();
}

class _GovernmentEditScreenState extends State<_GovernmentEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _phone;
  late final TextEditingController _lat;
  late final TextEditingController _lng;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _name = TextEditingController(text: p?.name ?? '');
    _address = TextEditingController(text: p?.address ?? '');
    _phone = TextEditingController(text: p?.phone ?? '');
    _lat = TextEditingController(text: p == null ? '' : p.latitude.toString());
    _lng = TextEditingController(text: p == null ? '' : p.longitude.toString());
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    _lat.dispose();
    _lng.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final place = GovernmentPlace(
        id: widget.initial?.id ?? FirestoreDataService.safeDocumentId(_name.text),
        name: _name.text.trim(),
        address: _address.text.trim(),
        phone: _phone.text.trim(),
        latitude: double.tryParse(_lat.text.trim()) ?? 0,
        longitude: double.tryParse(_lng.text.trim()) ?? 0,
      );
      await FirestoreDataService.saveGovernmentPlace(place);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.initial == null ? 'Thêm cơ quan' : 'Sửa cơ quan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_name, 'Tên cơ quan', required: true),
            _field(_address, 'Địa chỉ', required: true),
            _field(_phone, 'Số điện thoại', keyboard: TextInputType.phone),
            _field(_lat, 'Latitude', required: true, keyboard: TextInputType.number),
            _field(_lng, 'Longitude', required: true, keyboard: TextInputType.number),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(_saving ? 'Đang lưu...' : 'Lưu thay đổi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        validator: required
            ? (value) => (value ?? '').trim().isEmpty ? 'Không được để trống' : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
