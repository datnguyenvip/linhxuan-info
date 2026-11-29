class QuarterMergerInfo {
  final int newNumber;
  final List<int> oldNumbers;

  const QuarterMergerInfo({
    required this.newNumber,
    required this.oldNumbers,
  });

  String get newId => 'KP-${newNumber.toString().padLeft(2, '0')}';

  String get newName => 'Khu phố $newNumber';

  String get oldQuartersSentence {
    if (oldNumbers.isEmpty) return '';
    if (oldNumbers.length == 1) return 'Khu phố ${oldNumbers.first}';
    final head = oldNumbers
        .sublist(0, oldNumbers.length - 1)
        .map((n) => 'Khu phố $n')
        .join(', ');
    return '$head và Khu phố ${oldNumbers.last}';
  }

  String get fullDescription =>
      'Thành lập $newName trên cơ sở sáp nhập các $oldQuartersSentence.';

  String get compactOldQuarters => 'KP cũ: ${oldNumbers.join(', ')}';
}

class WardInfoData {
  WardInfoData._();

  static const String wardName = 'Phường Linh Xuân';
  static const String cityName = 'Thành phố Hồ Chí Minh';
  static const String appDisplayName = 'Linh Xuân Info';
  static const String establishedDate = '01/7/2025';
  static const String areaDisplay = '12,29 km²';
  static const String populationDisplay = '158.334 người';
  static const int oldQuarterCount = 63;
  static const int newQuarterCount = 18;
  static const String reorganizationDate = 'Tháng 7 năm 2026';

  static const String overviewParagraph1 =
      'Phường Linh Xuân là đơn vị hành chính cấp xã thuộc Thành phố Hồ Chí Minh; '
      'phường được thành lập và hoạt động từ ngày 01/7/2025 trên cơ sở sáp nhập '
      'toàn bộ diện tích tự nhiên, quy mô dân số các phường Linh Trung, phường '
      'Linh Xuân và một phần diện tích tự nhiên, quy mô dân số của phường Linh '
      'Tây thuộc thành phố Thủ Đức cũ.';

  static const String overviewParagraph2 =
      'Sau khi sắp xếp thành lập, phường Linh Xuân có diện tích tự nhiên '
      '12,29 km², quy mô dân số 158.334 người cư trú trên 63 khu phố thuộc các '
      'đơn vị hành chính cũ.';

  static const String reorganizationIntro =
      'Tháng 7 năm 2026, thực hiện chủ trương sắp xếp thôn, ấp, tổ dân phố cho '
      'phù hợp với tình hình mới, từ 63 khu phố hiện có, phường Linh Xuân đã '
      'sắp xếp thu gọn còn 18 khu phố, chi tiết cụ thể như sau:';

  static const String headquartersTitle =
      'Trung tâm chính trị, hành chính của phường Linh Xuân';
  static const String headquartersAddress =
      'Số 1262 đường Kha Vạn Cân, Khu phố 15 (Khu phố 50 cũ), '
      'phường Linh Xuân, Thành phố Hồ Chí Minh';
  static const double headquartersLatitude = 10.8644444444;
  static const double headquartersLongitude = 106.7614722222;

  static const List<QuarterMergerInfo> mergers = [
    QuarterMergerInfo(newNumber: 1, oldNumbers: [1, 5, 6, 20]),
    QuarterMergerInfo(newNumber: 2, oldNumbers: [2, 3, 4, 7]),
    QuarterMergerInfo(newNumber: 3, oldNumbers: [8, 11, 12, 13]),
    QuarterMergerInfo(newNumber: 4, oldNumbers: [14, 15, 16]),
    QuarterMergerInfo(newNumber: 5, oldNumbers: [9, 10, 17, 18]),
    QuarterMergerInfo(newNumber: 6, oldNumbers: [19, 21, 22, 27]),
    QuarterMergerInfo(newNumber: 7, oldNumbers: [23, 24, 25, 26]),
    QuarterMergerInfo(newNumber: 8, oldNumbers: [28, 29, 30]),
    QuarterMergerInfo(newNumber: 9, oldNumbers: [33, 34]),
    QuarterMergerInfo(newNumber: 10, oldNumbers: [35, 36]),
    QuarterMergerInfo(newNumber: 11, oldNumbers: [32, 37, 38]),
    QuarterMergerInfo(newNumber: 12, oldNumbers: [31, 39, 40]),
    QuarterMergerInfo(newNumber: 13, oldNumbers: [41, 42, 43, 46]),
    QuarterMergerInfo(newNumber: 14, oldNumbers: [44, 45, 47, 48]),
    QuarterMergerInfo(newNumber: 15, oldNumbers: [49, 50]),
    QuarterMergerInfo(newNumber: 16, oldNumbers: [51, 52, 54, 55]),
    QuarterMergerInfo(newNumber: 17, oldNumbers: [53, 56, 57, 58, 60]),
    QuarterMergerInfo(newNumber: 18, oldNumbers: [59, 61, 62, 63]),
  ];

  static final Map<int, QuarterMergerInfo> _byNewNumber = {
    for (final item in mergers) item.newNumber: item,
  };

  static final Map<int, QuarterMergerInfo> _byOldNumber = {
    for (final item in mergers)
      for (final oldNumber in item.oldNumbers) oldNumber: item,
  };

  static QuarterMergerInfo? findByNewNumber(int newNumber) =>
      _byNewNumber[newNumber];

  static QuarterMergerInfo? findByOldNumber(int oldNumber) =>
      _byOldNumber[oldNumber];

  static QuarterMergerInfo? findByQuarterIdOrName(String value) {
    final match = RegExp(r'\d+').firstMatch(value);
    if (match == null) return null;
    final number = int.tryParse(match.group(0) ?? '');
    if (number == null) return null;
    return _byNewNumber[number];
  }

  /// Trích xuất số khu phố nếu người dùng nhập kiểu "50", "KP50", "khu phố 50", "50 cũ"...
  static int? parseQuarterNumberQuery(String rawQuery) {
    final normalized = rawQuery
        .toLowerCase()
        .trim()
        .replaceAll('đ', 'd')
        .replaceAll(RegExp(r'[àáạảãâầấậẩẫăằắặẳẵ]'), 'a')
        .replaceAll(RegExp(r'[èéẹẻẽêềếệểễ]'), 'e')
        .replaceAll(RegExp(r'[ìíịỉĩ]'), 'i')
        .replaceAll(RegExp(r'[òóọỏõôồốộổỗơờớợởỡ]'), 'o')
        .replaceAll(RegExp(r'[ùúụủũưừứựửữ]'), 'u')
        .replaceAll(RegExp(r'[ỳýỵỷỹ]'), 'y');

    if (normalized.isEmpty) return null;

    final compact = normalized.replaceAll(RegExp(r'\s+'), ' ');
    final pattern = RegExp(
      r'^(?:(?:khu\s*pho|khupho|khu|kp)\s*[-:.]?\s*)?(\d{1,2})(?:\s*(?:cu|moi))?$',
    );
    final match = pattern.firstMatch(compact);
    if (match == null) return null;
    return int.tryParse(match.group(1) ?? '');
  }
}
