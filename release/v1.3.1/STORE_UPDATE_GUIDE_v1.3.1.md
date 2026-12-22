# Hướng dẫn hoàn tất cập nhật `Linh Xuân Info v1.3.1 (Build 10)` trên iOS & Android

Hiện tại cả **App Store (`id6840576056`)** và **Google Play (`vn.dodacdat.linhxuansmartmap`)** đang hiển thị bản **`1.3.0`**. Mã nguồn và bộ ảnh chụp màn hình ASO đã sẵn sàng ở phiên bản **`1.3.1+10`**. Làm theo đúng checklist ngắn gọn dưới đây để hoàn tất phát hành đồng bộ cả hai nền tảng.

---

## Phần 1. Xuất bản gói cài đặt lên 2 cửa hàng

### A. Nền tảng iOS (App Store / TestFlight — `v1.3.1`, Build `10`)

Bạn có **2 cách** đẩy bản `1.3.1 (10)` lên TestFlight (chỉ cần chọn **1 trong 2**):

#### Cách 1 — Bấm 1 nút trên Codemagic (Nhanh nhất, đã cấu hình sẵn từ bản `1.3.0`)
1. Mở [Codemagic.io](https://codemagic.io/) → chọn ứng dụng `datnguyenvip/linhxuan-info`.
2. Bấm **Start new build** → chọn nhánh `main` và workflow **`Linh Xuân Info - iOS TestFlight`**.
3. Codemagic sẽ tự lấy chứng chỉ trong nhóm `ios_signing_key`, tự cấp Provisioning Profile và đẩy thẳng bản `1.3.1 (10)` lên **App Store Connect → TestFlight**.

#### Cách 2 — Chạy trực tiếp trên GitHub Actions (`Build & Upload iOS TestFlight`)
Workflow `.github/workflows/ios_testflight.yml` đã được sửa lỗi ký chứng chỉ Xcode (`Apple Distribution` Manual Signing) và hỗ trợ **tự tạo Provisioning Profile** mà không cần tải file `.mobileprovision` thủ công.
- Repo đã có sẵn 2 secret: `BUILD_CERTIFICATE_BASE64` và `P12_PASSWORD`.
- Chỉ cần vào GitHub repo → **Settings → Secrets and variables → Actions**, thêm **3 secret App Store Connect API Key** (lấy từ *App Store Connect → Users and Access → Integrations → App Store Connect API*):
  - `ASC_API_KEY_ID`: Key ID (ví dụ `2X9R4HXF34`)
  - `ASC_ISSUER_ID`: Issuer ID (dạng UUID)
  - `ASC_API_KEY_BASE64`: nội dung file `AuthKey_XXXXXX.p8` mã hóa Base64 (`base64 -w0 AuthKey_XXXXXX.p8` hoặc PowerShell `[Convert]::ToBase64String([IO.File]::ReadAllBytes("AuthKey_XXXXXX.p8"))`)
  - *(Hoặc nếu không dùng API Key thì chỉ cần thêm 1 secret `PROVISIONING_PROFILE_BASE64` là file `.mobileprovision` mã hóa Base64 — workflow sẽ tự đọc `APPLE_TEAM_ID` và `PROVISIONING_PROFILE_NAME` từ bên trong file).*
- Sau đó vào tab **Actions → Build & Upload iOS TestFlight → Run workflow**.

---

### B. Nền tảng Android (Google Play Console — `v1.3.1`, `versionCode: 10`)

Bạn có **2 cách** tạo file `LinhXuanInfo-v1.3.1-10.aab` đã ký bằng Upload Keystore:

#### Cách 1 — Đóng gói tự động trên GitHub Actions (`Build Android Release (AAB & APK)`)
1. Vào GitHub repo → **Settings → Secrets and variables → Actions**, thêm 4 secret của Upload Keystore (file `.jks`/`.keystore` đã dùng để ký bản `1.3.0`):
   - `ANDROID_KEYSTORE_BASE64`: chuỗi Base64 của file `.jks` / `.keystore`
   - `ANDROID_KEYSTORE_PASSWORD`: mật khẩu keystore (`storePassword`)
   - `ANDROID_KEY_ALIAS`: tên alias (`keyAlias`)
   - `ANDROID_KEY_PASSWORD`: mật khẩu key (`keyPassword`)
2. Vào tab **Actions → Build Android Release (AAB & APK) → Run workflow**, tải gói **`LinhXuanInfo-v1.3.1-10.aab`** trong mục **Artifacts**.

#### Cách 2 — Build trực tiếp trên máy cá nhân có sẵn `android/key.properties`
```bash
git pull origin main
flutter pub get
flutter build appbundle --release
```
File `.aab` nằm tại: `build/app/outputs/bundle/release/app-release.aab`.

---

## Phần 2. Cập nhật thông tin cửa hàng & Ảnh ASO (Quan trọng)

### 1. Bộ 10 ảnh chụp màn hình ASO mới (đã chuẩn hóa kích thước)
- **App Store (iPhone 6.9" / 6.7" — `1290 × 2796 px`):** lấy 5 file trong `docs/store-screenshots/ios/` (`01` → `05`).
- **Google Play (Điện thoại — `1080 × 1920 px`):** lấy 5 file trong `docs/store-screenshots/android/` (`01` → `05`).

### 2. Chuyển ngôn ngữ hiển thị trên App Store từ `EN` sang `Tiếng Việt`
1. Mở [App Store Connect](https://appstoreconnect.apple.com/) → **Linh Xuân Info** → mục **General → App Information**:
   - Đổi **Primary Language (Ngôn ngữ chính)** sang **Vietnamese (Tiếng Việt)** *(nếu muốn thêm song ngữ thì bấm dấu `+` ở góc phải phần phiên bản `1.3.1` để thêm ngôn ngữ Vietnamese / English)*.
2. Trong phiên bản mới **`1.3.1`**, chọn bản build **`10`**, tải lên 5 ảnh trong `docs/store-screenshots/ios/` và dán nội dung bên dưới.

### 3. Nội dung "Có gì mới trong phiên bản 1.3.1" (Dùng chung cho cả App Store & Google Play)
```text
• Đồng bộ ngôn ngữ Tiếng Việt chuẩn trên toàn hệ thống.
• Thêm tiện ích Chia sẻ nhanh Linh Xuân Info qua Zalo/Facebook và nút Đánh giá ứng dụng ngay trong mục Thông tin.
• Tối ưu hiệu năng bản đồ 18 khu phố và tốc độ tìm kiếm trên hơn 4.000 địa điểm ăn uống, y tế, giáo dục, mua sắm quanh Phường Linh Xuân.
```

### 4. Mô tả ngắn / Văn bản quảng cáo (Promotional Text / Short Description ≤ 80 ký tự)
```text
Bản đồ 18 khu phố, đổi nhanh 63→18 khu phố & 4.000+ tiện ích Phường Linh Xuân.
```

### 5. Mô tả đầy đủ cập nhật cho v1.3.1 (Copy dán vào App Store Connect & Google Play Console)
```text
TUYÊN BỐ MIỄN TRỪ TRÁCH NHIỆM (DISCLAIMER):
Linh Xuân Info là ứng dụng tiện ích cộng đồng độc lập do cá nhân phát triển miễn phí phục vụ người dân. Ứng dụng KHÔNG đại diện, KHÔNG trực thuộc, KHÔNG liên kết chính thức và KHÔNG được ủy quyền bởi UBND Phường Linh Xuân, Công an Phường Linh Xuân hay bất kỳ cơ quan nhà nước nào.

NGUỒN THÔNG TIN THAM KHẢO CHÍNH THỨC (.GOV.VN):
Mọi thông tin giới thiệu hành chính, sắp xếp khu phố và hướng dẫn an toàn PCCC trong ứng dụng được tổng hợp từ các cổng thông tin công khai của cơ quan nhà nước:
- Trang thông tin điện tử Phường Linh Xuân: https://phuonglinhxuan.gov.vn
- Cổng thông tin điện tử TP. Hồ Chí Minh: https://hochiminhcity.gov.vn
- Cổng thông tin điện tử Chính phủ: https://chinhphu.vn
- Cổng thông tin điện tử Bộ Tư pháp: https://moj.gov.vn
- Cổng thông tin điện tử Công an TP. Hồ Chí Minh: https://catphcm.bocongan.gov.vn
- Cục Cảnh sát PCCC và CNCH: https://canhsatpccc.gov.vn

TÍNH NĂNG CHÍNH:
• Tra cứu chuyển đổi nhanh 63 khu phố cũ sang 18 khu phố mới tại địa bàn Phường Linh Xuân (TP. Hồ Chí Minh).
• 3 Danh bạ cộng đồng với hơn 4.000 địa điểm quanh bán kính 5 km: Ăn uống – Giải trí, Sức khỏe – Giáo dục, và Mua sắm (xem giờ mở cửa, gọi điện, chỉ đường GPS, gửi đánh giá & đề xuất địa điểm mới).
• Xem bản đồ ranh giới trực quan 18 khu phố và vị trí 163 trụ nước PCCC tham khảo.
• Tra cứu nhanh danh bạ công khai (cơ quan hành chính, CSKV, trực ban) và mở chỉ đường 1 chạm.
• Bảng tin cộng đồng có kiểm duyệt (phòng trọ, rao vặt, việc làm khu vực Linh Xuân – Làng Đại học – KCX Linh Trung) tích hợp công cụ Báo cáo vi phạm và Chặn người đăng.
• Hoàn toàn miễn phí, không quảng cáo.
```
