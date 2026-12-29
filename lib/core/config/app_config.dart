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
  static const String version = '1.3.2';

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
      'https://datnguyenvip.github.io/linh-xuan-privacy-policy.html';

  static const String nonAffiliationShort =
      'Ứng dụng tiện ích cộng đồng độc lập do cá nhân phát triển — KHÔNG đại diện, '
      'KHÔNG trực thuộc cơ quan nhà nước, UBND hay Công an Phường Linh Xuân.';

  static const String nonAffiliationFull =
      'Linh Xuân Info là ứng dụng tiện ích tra cứu cộng đồng độc lập do cá nhân '
      '($developerName) phát triển miễn phí phục vụ người dân. Ứng dụng KHÔNG đại diện, '
      'KHÔNG trực thuộc, KHÔNG liên kết chính thức và KHÔNG được ủy quyền bởi '
      'UBND Phường Linh Xuân, Công an Phường Linh Xuân hay bất kỳ cơ quan nhà nước nào. '
      'Mọi thông tin hành chính, khu phố, danh bạ liên hệ công khai và an toàn PCCC '
      'trong ứng dụng chỉ mang tính chất tham khảo từ các cổng thông tin chính thức '
      'đang hoạt động bên dưới.';

  /// Tất cả URL dưới đây đều được kiểm chứng HTTP 200 & chứng chỉ SSL hợp lệ toàn cầu
  /// (truy cập ổn định từ cả Việt Nam lẫn máy chủ quốc tế của kiểm duyệt viên Google Play).
  static const List<OfficialSourceItem> officialSources = [
    OfficialSourceItem(
      title: 'Cổng thông tin điện tử Phường Linh Xuân (TP. Hồ Chí Minh)',
      description:
          'Thông tin giới thiệu địa bàn, địa chỉ trụ sở hành chính (1262 Kha Vạn Cân), sắp xếp 18 khu phố và danh bạ công khai tại Phường Linh Xuân.',
      url: 'https://phuonglinhxuan.gov.vn/',
    ),
    OfficialSourceItem(
      title: 'Cổng thông tin điện tử Thành phố Hồ Chí Minh',
      description:
          'Thông tin đơn vị hành chính, sắp xếp khu phố và danh mục cơ quan hành chính nhà nước tại Thành phố Hồ Chí Minh.',
      url: 'https://hochiminhcity.gov.vn/',
    ),
    OfficialSourceItem(
      title: 'Cổng thông tin điện tử Bộ Công an',
      description:
          'Thông tin hướng dẫn công tác đảm bảo an ninh trật tự cơ sở, Cảnh sát khu vực và kiến thức an toàn phòng cháy chữa cháy (PCCC).',
      url: 'https://bocongan.gov.vn/',
    ),
    OfficialSourceItem(
      title: 'Cổng thông tin điện tử Bộ Tư pháp',
      description:
          'Cơ sở dữ liệu quốc gia về văn bản quy phạm pháp luật liên quan đến tổ chức chính quyền địa phương và sắp xếp thôn, tổ dân phố, khu phố.',
      url: 'https://moj.gov.vn/',
    ),
    OfficialSourceItem(
      title: 'Cổng thông tin điện tử Chính phủ nước CHXHCN Việt Nam',
      description:
          'Nghị quyết, văn bản chỉ đạo điều hành của Chính phủ về sắp xếp đơn vị hành chính cấp xã và công tác PCCC, cứu nạn cứu hộ.',
      url: 'https://chinhphu.vn/',
    ),
  ];
}
