class OfficialSourceItem {
  final String title;
  final String description;
  final String url;

  const OfficialSourceItem({
    required this.title,
    required this.description,
    required this.url,
  });
}

class AppConfig {
  AppConfig._();

  static const String appName = 'Linh Xuân Info';
  static const String englishName = 'Linh Xuân Info';
  static const String slogan =
      'Cẩm nang tra cứu địa bàn & tiện ích cộng đồng độc lập';
  static const String version = '1.2.1';

  static const String developerName = 'Nguyễn Đắc Đạt';
  static const String supportEmail = 'dodacnhadat2024@gmail.com';

  /// URL Chính sách quyền riêng tư công khai dùng trên Google Play Console & trong ứng dụng.
  static const String privacyPolicyUrl =
      'https://sites.google.com/view/linh-xuan-smart-map/trang-ch%E1%BB%A7';

  static const String nonAffiliationShort =
      'Ứng dụng tiện ích cộng đồng độc lập do cá nhân phát triển — KHÔNG đại diện, '
      'KHÔNG trực thuộc cơ quan nhà nước, UBND hay Công an Phường Linh Xuân.';

  static const String nonAffiliationFull =
      'Linh Xuân Info là ứng dụng tiện ích tra cứu cộng đồng độc lập do cá nhân '
      '($developerName) phát triển miễn phí phục vụ người dân. Ứng dụng KHÔNG đại diện, '
      'KHÔNG trực thuộc, KHÔNG liên kết chính thức và KHÔNG được ủy quyền bởi '
      'UBND Phường Linh Xuân, Công an Phường Linh Xuân hay bất kỳ cơ quan nhà nước nào. '
      'Mọi thông tin hành chính trong ứng dụng chỉ mang tính chất tham khảo từ các '
      'nguồn công khai chính thức bên dưới.';

  static const List<OfficialSourceItem> officialSources = [
    OfficialSourceItem(
      title: 'Cổng thông tin điện tử Bộ Tư pháp — Văn bản quy phạm pháp luật',
      description:
          'Hệ thống văn bản pháp luật và Nghị quyết sắp xếp các đơn vị hành chính cấp xã thuộc TP. Hồ Chí Minh.',
      url: 'https://moj.gov.vn',
    ),
    OfficialSourceItem(
      title: 'Cổng thông tin điện tử Thành phố Hồ Chí Minh',
      description:
          'Thông tin hành chính, địa giới, tổ chức khu phố và danh mục cơ quan hành chính tại TP. Hồ Chí Minh.',
      url: 'https://hochiminhcity.gov.vn',
    ),
    OfficialSourceItem(
      title: 'Cổng thông tin điện tử Công an TP. Hồ Chí Minh',
      description:
          'Thông tin tuyên truyền an ninh trật tự và danh bạ trực ban công khai trên địa bàn thành phố.',
      url: 'https://catphcm.bocongan.gov.vn',
    ),
    OfficialSourceItem(
      title: 'Cục Cảnh sát PCCC và CNCH — Bộ Công an',
      description:
          'Thông tin hướng dẫn an toàn phòng cháy chữa cháy và cứu nạn cứu hộ.',
      url: 'https://canhsatpccc.gov.vn',
    ),
  ];
}
