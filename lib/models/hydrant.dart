class Hydrant {
  final String id;
  final String code;
  final String name;
  final String address;
  final String quarter;
  final String type;
  final String status;
  final String priority;
  final double latitude;
  final double longitude;
  final String managementUnit;
  final String personInCharge;
  final String phone;
  final String note;
  final List<String> photos;

  const Hydrant({
    required this.id,
    required this.code,
    required this.name,
    required this.address,
    required this.quarter,
    required this.type,
    required this.status,
    required this.priority,
    required this.latitude,
    required this.longitude,
    required this.managementUnit,
    required this.personInCharge,
    required this.phone,
    required this.note,
    this.photos = const [],
  });

  factory Hydrant.fromJson(Map<String, dynamic> json) {
    final lat = _toDouble(json['latitude']);
    final lng = _toDouble(json['longitude']);
    final code = _text(json['ma_tru'] ?? json['code'] ?? json['id']);
    final name = _text(
      json['ten_hien_thi'] ?? json['name'] ?? '$code - Trụ nước',
    );
    final rawPhotos = json['photos'] ?? json['hinh_anh'] ?? json['imageUrl'];

    return Hydrant(
      id: _text(json['id'] ?? code),
      code: code,
      name: name,
      address: _text(json['dia_chi'] ?? json['address']),
      quarter: _text(json['khu_pho'] ?? json['quarter']),
      type: _text(json['loai_tru'] ?? json['type']),
      status: _text(
        json['tinh_trang'] ?? json['status'],
        fallback: 'Chưa cập nhật',
      ),
      priority: _text(
        json['muc_uu_tien'] ?? json['priority'],
        fallback: 'Chưa cập nhật',
      ),
      latitude: lat,
      longitude: lng,
      managementUnit: _text(
        json['don_vi_quan_ly'] ?? json['managementUnit'],
        fallback: 'Chưa cập nhật',
      ),
      personInCharge: _text(
        json['nguoi_phu_trach'] ?? json['personInCharge'],
        fallback: 'Chưa cập nhật',
      ),
      phone: _text(
        json['sdt_phu_trach'] ?? json['phone'],
        fallback: 'Chưa cập nhật',
      ),
      note: _text(
        json['ghi_chu'] ?? json['note'],
        fallback: 'Không có ghi chú.',
      ),
      photos: _photos(rawPhotos),
    );
  }

  String get coordinateText =>
      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  String get googleMapsUrl =>
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';

  String get directionsUrl =>
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';

  String get searchText => [
    code,
    name,
    address,
    quarter,
    type,
    status,
    managementUnit,
    personInCharge,
  ].join(' ').toLowerCase().replaceAll('-', '').replaceAll(' ', '');

  static String _text(dynamic value, {String fallback = ''}) {
    final text = (value ?? '').toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse((value ?? '0').toString().trim()) ?? 0;
  }

  static List<String> _photos(dynamic value) {
    if (value is List) {
      return value
          .map((e) => e.toString())
          .where((e) => e.trim().isNotEmpty)
          .toList();
    }
    final text = (value ?? '').toString().trim();
    if (text.isEmpty) return const ['assets/images/logo_linh_xuan.png'];
    return [text];
  }
}
