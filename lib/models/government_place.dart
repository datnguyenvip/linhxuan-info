class GovernmentPlace {
  final String id;
  final String name;
  final String address;
  final String phone;
  final double latitude;
  final double longitude;

  const GovernmentPlace({
    required this.id,
    required this.name,
    required this.address,
    this.phone = '',
    required this.latitude,
    required this.longitude,
  });

  factory GovernmentPlace.fromMap(String id, Map<String, dynamic> map) {
    return GovernmentPlace(
      id: id,
      name: _text(map['name']),
      address: _text(map['address']),
      phone: _text(map['phone']),
      latitude: _toDouble(map['latitude']),
      longitude: _toDouble(map['longitude']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'address': address,
        'phone': phone,
        'latitude': latitude,
        'longitude': longitude,
      };

  static String _text(dynamic value) => (value ?? '').toString().trim();

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse((value ?? '').toString().trim()) ?? 0;
  }
}
