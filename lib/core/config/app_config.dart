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
  static const String version = '1.3.1';

  static const String developerName = 'Nguyễn Đắc Đạt';
  static const String supportEmail = 'dodacnhadat2024@gmail.com';

  static const String iosAppStoreId = '6840576056';
  static const String androidPackageId = 'vn.dodacdat.linhxuansmartmap';
  static const String landingPageUrl =
      'https://datnguyenvip.github.io/linh-xuan-smart-map.html';
  static const String smartDownloadUrl =
      'https://datnguyenvip.github.io/linh-xuan-smart-map.html?go=1';
  static const String googlePlayUrl =
      'https://play.google.com/store/apps/details?id=$androidPackageId';
  static const String appStoreReviewUrl =
      'https://apps.apple.com/vn/app/id$iosAppStoreId?action=write-review';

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
      title: 'Trang thông tin điện tử Phường Linh Xuân (TP. Hồ Chí Minh)',
      description:
          'Thông tin hành chính, địa chỉ trụ sở (1262 Kha Vạn Cân), khu phố và danh bạ công khai tại phường Linh Xuân.',
      url: 'https://phuonglinhxuan.gov.vn/',
    ),
    OfficialSourceItem(
      title: 'Cổng thông tin điện tử Thành phố Hồ Chí Minh',
      description:
          'Thông tin hành chính, sắp xếp đơn vị hành chính, khu phố và danh mục cơ quan nhà nước tại TP. Hồ Chí Minh.',
      url: 'https://hochiminhcity.gov.vn/',
    ),
    OfficialSourceItem(
      title: 'Cổng thông tin điện tử Chính phủ nước CHXHCN Việt Nam',
      description:
          'Văn bản quy phạm pháp luật, Nghị quyết sắp xếp đơn vị hành chính cấp xã và hướng dẫn an toàn PCCC, ANTT.',
      url: 'https://chinhphu.vn/',
    ),
  ];
}
