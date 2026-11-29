class QuarterOfficer {
  final String name;
  final String phone;

  const QuarterOfficer({
    required this.name,
    this.phone = '',
  });

  factory QuarterOfficer.fromJson(dynamic value) {
    if (value is Map) {
      final json = Map<String, dynamic>.from(value);
      return QuarterOfficer(
        name: _text(json['name'] ?? json['ten'] ?? json['officer']),
        phone: _text(json['phone'] ?? json['sdt'] ?? json['so_dien_thoai']),
      );
    }

    // Tương thích dữ liệu cũ: "officers": ["Tên CSKV", ...]
    return QuarterOfficer(name: _text(value));
  }

  String get searchText => '$name $phone'.trim();

  static String _text(dynamic value) => (value ?? '').toString().trim();
}

class Quarter {
  final String id;
  final String name;
  final double areaHa;
  final int households;
  final String leader;
  final String secretary;
  final List<QuarterOfficer> officers;
  final String address;
  final double latitude;
  final double longitude;

  const Quarter({
    required this.id,
    required this.name,
    required this.areaHa,
    required this.households,
    required this.leader,
    required this.secretary,
    required this.officers,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory Quarter.fromJson(Map<String, dynamic> json) {
    return Quarter(
      id: _text(json['id']),
      name: _text(json['name']),
      areaHa: _toDouble(json['areaHa']),
      households: _toInt(json['households']),
      leader: _text(json['leader']),
      secretary: _text(json['secretary']),
      officers: _officerList(json['officers']),
      address: _text(json['address']),
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
    );
  }

  String get directionsUrl =>
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';

  String get searchText => [
        id,
        name,
        leader,
        secretary,
        address,
        ...officers.map((officer) => officer.searchText),
      ].join(' ').toLowerCase();

  static String _text(dynamic value) => (value ?? '').toString().trim();

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse((value ?? '0').toString().trim()) ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse((value ?? '0').toString().replaceAll(',', '').trim()) ??
        0;
  }

  static List<QuarterOfficer> _officerList(dynamic value) {
    if (value is! List) return const [];
    return value
        .map(QuarterOfficer.fromJson)
        .where((officer) => officer.name.isNotEmpty)
        .toList(growable: false);
  }
}
