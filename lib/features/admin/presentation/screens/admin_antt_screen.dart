import 'package:flutter/material.dart';

import '../../../../models/app_contact_settings.dart';
import '../../../../services/firestore_data_service.dart';

class AdminAnttScreen extends StatefulWidget {
  const AdminAnttScreen({super.key});

  @override
  State<AdminAnttScreen> createState() => _AdminAnttScreenState();
}

class _AdminAnttScreenState extends State<AdminAnttScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final settings = await FirestoreDataService.loadAnttSettings();
    _title.text = settings.dutyTitle;
    _address.text = settings.dutyAddress;
    _phone.text = settings.dutyPhone;
    _lat.text = settings.latitude.toString();
    _lng.text = settings.longitude.toString();
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _title.dispose();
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
      final settings = AppContactSettings(
        dutyTitle: _title.text.trim(),
        dutyAddress: _address.text.trim(),
        dutyPhone: _phone.text.trim(),
        latitude: double.tryParse(_lat.text.trim()) ?? 0,
        longitude: double.tryParse(_lng.text.trim()) ?? 0,
      );
      await FirestoreDataService.saveAnttSettings(settings);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã cập nhật thông tin Phản ánh ANTT.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Phản ánh ANTT')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _field(_title, 'Tên đơn vị trực ban', required: true),
                  _field(_address, 'Địa chỉ', required: true),
                  _field(_phone, 'Số điện thoại trực ban', required: true, keyboard: TextInputType.phone),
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
