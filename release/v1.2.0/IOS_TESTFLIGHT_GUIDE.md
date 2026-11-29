# Hướng dẫn xuất file `.ipa` iOS TestFlight cho Linh Xuân Info (v1.2.0+4)

> **Lưu ý:** Apple chỉ cho phép biên dịch và ký file `.ipa` cho TestFlight trên **macOS + Xcode** (không thể biên dịch trực tiếp `.ipa` trên Windows). Dự án đã được cấu hình sẵn iOS (`CFBundleDisplayName = Linh Xuân Info`, `PRODUCT_BUNDLE_IDENTIFIER = vn.dodacdat.linhxuansmartmap`, quyền Thư viện ảnh & Camera trong `Info.plist`, phiên bản `1.2.0+4`) và đẩy sẵn lên GitHub `datnguyenvip/linhxuan-info`.

## Cách 1: Chạy trực tiếp trên GitHub Actions (đã có sẵn workflow `.github/workflows/ios_testflight.yml`)
1. Vào GitHub repo → **Settings → Secrets and variables → Actions → New repository secret**, thêm các secret:
   - `GOOGLE_SERVICE_INFO_PLIST_BASE64`: nội dung file `GoogleService-Info.plist` (tải từ Firebase Console cho iOS app `vn.dodacdat.linhxuansmartmap`) mã hóa Base64.
   - `BUILD_CERTIFICATE_BASE64`: chứng chỉ Apple Distribution (`.p12`) mã hóa Base64.
   - `P12_PASSWORD`: mật khẩu file `.p12`.
   - `PROVISIONING_PROFILE_BASE64`: file App Store Provisioning Profile (`.mobileprovision`) mã hóa Base64.
   - `PROVISIONING_PROFILE_NAME`: tên của Provisioning Profile.
   - `APPLE_TEAM_ID`: Team ID tài khoản Apple Developer (10 ký tự).
   - `KEYCHAIN_PASSWORD`: chuỗi mật khẩu bất kỳ cho keychain tạm trên runner.
   - *(Để tự động đẩy thẳng lên TestFlight)* thêm `ASC_API_KEY_ID`, `ASC_ISSUER_ID`, `ASC_API_KEY_BASE64` (App Store Connect API Key `.p8` mã hóa Base64).
2. Vào tab **Actions → Build & Upload iOS TestFlight → Run workflow**.

## Cách 2: Dùng Codemagic kết nối GitHub (đơn giản nhất — tự ký & đẩy TestFlight)
1. Đăng nhập [Codemagic.io](https://codemagic.io/) bằng GitHub và chọn repo `datnguyenvip/linhxuan-info` (file `codemagic.yaml` đã được chuẩn bị sẵn).
2. Thêm file `ios/Runner/GoogleService-Info.plist` vào repo hoặc biến môi trường Codemagic.
3. Trong **Codemagic → Teams → Integrations**, kết nối **App Store Connect API key** với tên `codemagic`.
4. Bấm **Start new build** với workflow `Linh Xuân Info - iOS TestFlight`.
