import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../services/firestore_data_service.dart';

class AdminHydrantsScreen extends StatefulWidget {
  const AdminHydrantsScreen({super.key});

  @override
  State<AdminHydrantsScreen> createState() => _AdminHydrantsScreenState();
}

class _AdminHydrantsScreenState extends State<AdminHydrantsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý trụ nước PCCC')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const _HydrantEditScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Thêm trụ'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Tìm mã trụ, địa chỉ, khu phố...',
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirestoreDataService.db
                  .collection(FirestoreDataService.hydrantsCollection)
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
                  final haystack = [
                    doc.id,
                    data['ma_tru'],
                    data['code'],
                    data['ten_hien_thi'],
                    data['name'],
                    data['dia_chi'],
                    data['address'],
                    data['khu_pho'],
                    data['quarter'],
                  ].whereType<Object>().join(' ').toLowerCase();
                  return haystack.contains(_query);
                }).toList()
                  ..sort((a, b) {
                    final ac = (a.data()['ma_tru'] ?? a.data()['code'] ?? a.id).toString();
                    final bc = (b.data()['ma_tru'] ?? b.data()['code'] ?? b.id).toString();
                    return ac.compareTo(bc);
                  });

                if (docs.isEmpty) {
                  return const Center(child: Text('Chưa có dữ liệu trụ nước trên Firebase.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 100),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();
                    final code = (data['ma_tru'] ?? data['code'] ?? doc.id).toString();
                    final address = (data['dia_chi'] ?? data['address'] ?? '').toString();
                    final quarter = (data['khu_pho'] ?? data['quarter'] ?? '').toString();
                    return Card(
                      elevation: 0,
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.local_fire_department_rounded),
                        ),
                        title: Text(code, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text([address, quarter].where((e) => e.trim().isNotEmpty).join(' • ')),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => _HydrantEditScreen(
                                    documentId: doc.id,
                                    initial: data,
                                  ),
                                ),
                              );
                            } else if (value == 'delete') {
                              _delete(doc.id, code);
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

  Future<void> _delete(String id, String code) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa trụ nước?'),
        content: Text('Bạn có chắc muốn xóa $code?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xóa')),
        ],
      ),
    );
    if (ok != true) return;
    await FirestoreDataService.db
        .collection(FirestoreDataService.hydrantsCollection)
        .doc(id)
        .delete();
  }
}

class _HydrantEditScreen extends StatefulWidget {
  final String? documentId;
  final Map<String, dynamic>? initial;

  const _HydrantEditScreen({this.documentId, this.initial});

  @override
  State<_HydrantEditScreen> createState() => _HydrantEditScreenState();
}

class _HydrantEditScreenState extends State<_HydrantEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> c;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.initial ?? const <String, dynamic>{};
    String v(String a, [String? b]) => (data[a] ?? (b == null ? null : data[b]) ?? '').toString();
    c = {
      'code': TextEditingController(text: v('ma_tru', 'code')),
      'name': TextEditingController(text: v('ten_hien_thi', 'name')),
      'address': TextEditingController(text: v('dia_chi', 'address')),
      'quarter': TextEditingController(text: v('khu_pho', 'quarter')),
      'type': TextEditingController(text: v('loai_tru', 'type')),
      'status': TextEditingController(text: v('tinh_trang', 'status')),
      'priority': TextEditingController(text: v('muc_uu_tien', 'priority')),
      'latitude': TextEditingController(text: v('latitude')),
      'longitude': TextEditingController(text: v('longitude')),
      'managementUnit': TextEditingController(text: v('don_vi_quan_ly', 'managementUnit')),
      'personInCharge': TextEditingController(text: v('nguoi_phu_trach', 'personInCharge')),
      'phone': TextEditingController(text: v('sdt_phu_trach', 'phone')),
      'note': TextEditingController(text: v('ghi_chu', 'note')),
    };
  }

  @override
  void dispose() {
    for (final controller in c.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final code = c['code']!.text.trim();
      final id = widget.documentId ?? FirestoreDataService.safeDocumentId(code);
      final map = <String, dynamic>{
        'id': widget.initial?['id'] ?? code,
        'ma_tru': code,
        'ten_hien_thi': c['name']!.text.trim(),
        'dia_chi': c['address']!.text.trim(),
        'khu_pho': c['quarter']!.text.trim(),
        'loai_tru': c['type']!.text.trim(),
        'tinh_trang': c['status']!.text.trim(),
        'muc_uu_tien': c['priority']!.text.trim(),
        'latitude': double.tryParse(c['latitude']!.text.trim()) ?? 0,
        'longitude': double.tryParse(c['longitude']!.text.trim()) ?? 0,
        'don_vi_quan_ly': c['managementUnit']!.text.trim(),
        'nguoi_phu_trach': c['personInCharge']!.text.trim(),
        'sdt_phu_trach': c['phone']!.text.trim(),
        'ghi_chu': c['note']!.text.trim(),
      };
      await FirestoreDataService.db
          .collection(FirestoreDataService.hydrantsCollection)
          .doc(id)
          .set(map, SetOptions(merge: true));
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.documentId == null ? 'Thêm trụ nước' : 'Sửa trụ nước')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field('Mã trụ', 'code', required: true),
            _field('Tên hiển thị', 'name'),
            _field('Địa chỉ', 'address'),
            _field('Khu phố', 'quarter'),
            _field('Loại trụ', 'type'),
            _field('Tình trạng', 'status'),
            _field('Mức ưu tiên', 'priority'),
            _field('Latitude', 'latitude', keyboard: TextInputType.number),
            _field('Longitude', 'longitude', keyboard: TextInputType.number),
            _field('Đơn vị quản lý', 'managementUnit'),
            _field('Người phụ trách', 'personInCharge'),
            _field('Số điện thoại', 'phone', keyboard: TextInputType.phone),
            _field('Ghi chú', 'note', maxLines: 3),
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
    String label,
    String key, {
    bool required = false,
    int maxLines = 1,
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c[key],
        maxLines: maxLines,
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
