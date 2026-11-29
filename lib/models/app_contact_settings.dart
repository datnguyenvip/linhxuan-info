class AppContactSettings {
  final String dutyTitle;
  final String dutyAddress;
  final String dutyPhone;
  final double latitude;
  final double longitude;

  const AppContactSettings({
    required this.dutyTitle,
    required this.dutyAddress,
    required this.dutyPhone,
    required this.latitude,
    required this.longitude,
  });

  factory AppContactSettings.fromMap(Map<String, dynamic> map) {
    return AppContactSettings(
      dutyTitle: _text(
        map['dutyTitle'],
        fallback: 'Công an Phường Linh Xuân (Dịch vụ Hành chính công)',
      ),
      dutyAddress: _text(
        map['dutyAddress'],
        fallback: '81 Hoàng Cầm, phường Linh Xuân, TP.HCM',
      ),
      dutyPhone: _text(map['dutyPhone'], fallback: '02838975500'),
      latitude: _toDouble(map['latitude'], fallback: 10.8785277778),
      longitude: _toDouble(map['longitude'], fallback: 106.7665277778),
    );
  }

  Map<String, dynamic> toMap() => {
        'dutyTitle': dutyTitle,
        'dutyAddress': dutyAddress,
        'dutyPhone': dutyPhone,
        'latitude': latitude,
        'longitude': longitude,
      };

  static String _text(dynamic value, {required String fallback}) {
    final text = (value ?? '').toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static double _toDouble(dynamic value, {required double fallback}) {
    if (value is num) return value.toDouble();
    return double.tryParse((value ?? '').toString().trim()) ?? fallback;
  }
}
