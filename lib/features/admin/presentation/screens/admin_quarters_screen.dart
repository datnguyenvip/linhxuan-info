import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../services/firestore_data_service.dart';

class AdminQuartersScreen extends StatefulWidget {
  const AdminQuartersScreen({super.key});

  @override
  State<AdminQuartersScreen> createState() => _AdminQuartersScreenState();
}

class _AdminQuartersScreenState extends State<AdminQuartersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Khu phố & CSKV')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const _QuarterEditScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Thêm khu phố'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Tìm khu phố hoặc CSKV...',
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirestoreDataService.db
                  .collection(FirestoreDataService.quartersCollection)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Không thể tải dữ liệu: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs.where((doc) {
                  if (_query.isEmpty) return true;
                  final data = doc.data();
                  final officers = data['officers'] is List
                      ? (data['officers'] as List).map((e) => e.toString()).join(' ')
                      : '';
                  final haystack = '${doc.id} ${data['name'] ?? ''} $officers'.toLowerCase();
                  return haystack.contains(_query);
                }).toList()
                  ..sort((a, b) => a.id.compareTo(b.id));

                if (docs.isEmpty) {
                  return const Center(child: Text('Chưa có dữ liệu khu phố trên Firebase.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 100),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();
                    final officers = data['officers'] is List ? data['officers'] as List : const [];
                    return Card(
                      elevation: 0,
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.location_city_rounded)),
                        title: Text(
                          (data['name'] ?? doc.id).toString(),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('${officers.length} CSKV'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => _QuarterEditScreen(
                                    documentId: doc.id,
                                    initial: data,
                                  ),
                                ),
                              );
                            } else if (value == 'delete') {
                              _delete(doc.id, (data['name'] ?? doc.id).toString());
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
          ),
        ],
      ),
    );
  }

  Future<void> _delete(String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa khu phố?'),
        content: Text('Xóa $name và danh sách CSKV bên trong?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xóa')),
        ],
      ),
    );
    if (ok != true) return;
    await FirestoreDataService.db
        .collection(FirestoreDataService.quartersCollection)
        .doc(id)
        .delete();
  }
}

class _QuarterEditScreen extends StatefulWidget {
  final String? documentId;
  final Map<String, dynamic>? initial;

  const _QuarterEditScreen({this.documentId, this.initial});

  @override
  State<_QuarterEditScreen> createState() => _QuarterEditScreenState();
}

class _OfficerControllers {
  final TextEditingController name;
  final TextEditingController phone;

  _OfficerControllers({String name = '', String phone = ''})
      : name = TextEditingController(text: name),
        phone = TextEditingController(text: phone);

  void dispose() {
    name.dispose();
    phone.dispose();
  }
}

class _QuarterEditScreenState extends State<_QuarterEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _id;
  late final TextEditingController _name;
  late final TextEditingController _area;
  late final TextEditingController _households;
  late final TextEditingController _leader;
  late final TextEditingController _secretary;
  late final TextEditingController _address;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  final List<_OfficerControllers> _officers = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.initial ?? const <String, dynamic>{};
    String v(String key) => (data[key] ?? '').toString();
    _id = TextEditingController(text: widget.documentId ?? v('id'));
    _name = TextEditingController(text: v('name'));
    _area = TextEditingController(text: v('areaHa'));
    _households = TextEditingController(text: v('households'));
    _leader = TextEditingController(text: v('leader'));
    _secretary = TextEditingController(text: v('secretary'));
    _address = TextEditingController(text: v('address'));
    _latitude = TextEditingController(text: v('latitude'));
    _longitude = TextEditingController(text: v('longitude'));

    final officers = data['officers'];
    if (officers is List) {
      for (final item in officers) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          _officers.add(
            _OfficerControllers(
              name: (map['name'] ?? map['ten'] ?? '').toString(),
              phone: (map['phone'] ?? map['sdt'] ?? '').toString(),
            ),
          );
        } else {
          _officers.add(_OfficerControllers(name: item.toString()));
        }
      }
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _id,
      _name,
      _area,
      _households,
      _leader,
      _secretary,
      _address,
      _latitude,
      _longitude,
    ]) {
      controller.dispose();
    }
    for (final officer in _officers) {
      officer.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final docId = widget.documentId ?? FirestoreDataService.safeDocumentId(_id.text);
      final map = <String, dynamic>{
        'id': _id.text.trim(),
        'name': _name.text.trim(),
        'areaHa': double.tryParse(_area.text.trim()) ?? 0,
        'households': int.tryParse(_households.text.trim()) ?? 0,
        'leader': _leader.text.trim(),
        'secretary': _secretary.text.trim(),
        'address': _address.text.trim(),
        'latitude': double.tryParse(_latitude.text.trim()) ?? 0,
        'longitude': double.tryParse(_longitude.text.trim()) ?? 0,
        'officers': _officers
            .where((o) => o.name.text.trim().isNotEmpty)
            .map((o) => {
                  'name': o.name.text.trim(),
                  'phone': o.phone.text.trim(),
                })
            .toList(),
      };
      await FirestoreDataService.db
          .collection(FirestoreDataService.quartersCollection)
          .doc(docId)
          .set(map, SetOptions(merge: true));
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _addOfficer() {
    setState(() => _officers.add(_OfficerControllers()));
  }

  void _removeOfficer(int index) {
    final removed = _officers.removeAt(index);
    removed.dispose();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.documentId == null ? 'Thêm khu phố' : 'Sửa khu phố')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_id, 'Mã khu phố (VD: KP-1)', required: true, enabled: widget.documentId == null),
            _field(_name, 'Tên khu phố', required: true),
            _field(_area, 'Diện tích (ha)', keyboard: TextInputType.number),
            _field(_households, 'Số hộ', keyboard: TextInputType.number),
            _field(_leader, 'Trưởng khu phố'),
            _field(_secretary, 'Bí thư'),
            _field(_address, 'Địa chỉ'),
            _field(_latitude, 'Latitude', keyboard: TextInputType.number),
            _field(_longitude, 'Longitude', keyboard: TextInputType.number),
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: Text('CSKV phụ trách', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                TextButton.icon(
                  onPressed: _addOfficer,
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Thêm CSKV'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_officers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Chưa có CSKV.', style: TextStyle(color: Colors.black54)),
              ),
            ...List.generate(_officers.length, (index) {
              final officer = _officers[index];
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text('CSKV ${index + 1}', style: const TextStyle(fontWeight: FontWeight.w700))),
                          IconButton(
                            tooltip: 'Xóa CSKV',
                            onPressed: () => _removeOfficer(index),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      ),
                      TextFormField(
                        controller: officer.name,
                        decoration: const InputDecoration(labelText: 'Họ tên'),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: officer.phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'Số điện thoại'),
                      ),
                    ],
                  ),
                ),
              );
            }),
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
    bool enabled = true,
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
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
