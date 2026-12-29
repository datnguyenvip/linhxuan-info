# Changelog

## 1.3.2+11 (2026-12-29)
- Khắc phục cảnh báo CH Play (*Misleading Claims — Đường liên kết đến nguồn bị hỏng hoặc không truy cập được*): loại bỏ hoàn toàn 2 URL hỏng/chặn IP quốc tế (`catphcm.bocongan.gov.vn`, `canhsatpccc.gov.vn`) và đồng bộ 5 nguồn `.gov.vn` / `chinhphu.vn` hoạt động `HTTP 200` + SSL hợp lệ toàn cầu.
- Gắn `GovernmentDisclaimerBanner` lên đầy đủ các màn hình tra cứu Khu phố & Trụ nước PCCC, bổ sung nút mở trang Chính sách quyền riêng tư (`linh-xuan-privacy-policy.html`) và chú thích song ngữ trên màn hình Quản trị viên.
- Bổ sung kiểm soát UGC (Đồng ý Quy tắc cộng đồng, Báo cáo vi phạm, Ẩn đánh giá, Chặn người đánh giá) cho mục Đánh giá địa điểm.

## 1.3.1+10 (2026-12-22)
- Cấu hình ngôn ngữ gốc Tiếng Việt (`vi`) cho iOS/App Store (`Info.plist`, `project.pbxproj`, `flutter_localizations`).
- Tích hợp `AppReviewService` (In-App Review tự nhiên từ thao tác hữu ích thứ 3, giãn cách 90 ngày).
- Bổ sung mục **Đánh giá ứng dụng** & **Chia sẻ Linh Xuân Info** (Smart Link 2 nền tảng) trong màn hình Thông tin.
- Bổ sung bộ 10 ảnh chụp màn hình ASO chuẩn App Store (`1290x2796`) và Google Play (`1080x1920`) tại `docs/store-screenshots/`.
- Khắc phục lỗi ký chứng chỉ Apple Distribution trên GitHub Actions (`ios_testflight.yml`, hỗ trợ tự tạo Provisioning Profile qua App Store Connect API) và bổ sung workflow đóng gói Android `.aab`/`.apk` (`android_release.yml`).

## 1.3.0+9 (2026-12-10)
- Bổ sung 3 danh bạ cộng đồng với 4.080 địa điểm quanh Phường Linh Xuân (≤ 5 km): Ăn uống – Giải trí, Sức khỏe – Giáo dục, Mua sắm.
- Thiết kế lại thanh điều hướng 2 hàng trực quan, thẻ 2 cột không cắt chữ và giới hạn iOS Dynamic Type.
- Hỗ trợ gửi đánh giá, đề xuất địa điểm mới và báo cáo sai sót thông tin.

## 1.2.1+5 (2026-12-03)
- Cập nhật biểu tượng trung tính, tuyên bố miễn trừ trách nhiệm cơ quan nhà nước & nguồn `.gov.vn`.
- Tích hợp kiểm duyệt UGC, báo cáo/chặn người đăng và trang Chính sách quyền riêng tư.

## 1.2.0+4 (2026-11-29)
- Giới thiệu Phường Linh Xuân mới, tra cứu chuyển đổi 63 → 18 khu phố, bản đồ ranh giới 18 khu phố, bảng tin cộng đồng & CI iOS.

## 0.6.0
- Danh sách, tìm kiếm và bộ lọc trụ nước PCCC theo khu phố & tình trạng.
