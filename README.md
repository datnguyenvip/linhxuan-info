# Linh Xuân Info (v1.2.0)

Ứng dụng tra cứu thông tin địa bàn **Phường Linh Xuân, Thành phố Hồ Chí Minh** (miễn phí, không quảng cáo, không thu thập dữ liệu cá nhân).

## Tính năng chính
- **Giao diện thanh Tab ngang gọn gàng:** 4 tab `Trang chủ` | `Khu phố` | `Thông tin trong phường` | `Thông tin`, hỗ trợ vuốt ngang chuyển tab mượt mà, các mục thu gọn chạm vào mới bung nội dung.
- **Giới thiệu Phường Linh Xuân:** Thông tin thành lập từ ngày `01/7/2025`, diện tích tự nhiên `12,29 km²`, dân số `158.334 người`, địa chỉ Trung tâm chính trị, hành chính tại *Số 1262 đường Kha Vạn Cân, Khu phố 15 (Khu phố 50 cũ), phường Linh Xuân, Thành phố Hồ Chí Minh*.
- **Tra cứu khu phố cũ → mới (63 → 18):** Chuyển đổi nhanh 63 khu phố cũ sang 18 khu phố mới (sắp xếp tháng 7/2026).
- **Bản đồ ranh giới 18 khu phố:** Chạm vào từng khu phố để xem ranh giới trực quan trên bản đồ (hỗ trợ chế độ đường phố / vệ tinh, toàn màn hình và mở Google My Maps).
- **Thông tin trong phường:** Cho phép người dân đăng tin kèm hình ảnh (cho thuê phòng trọ, bán nhà, tuyển dụng, rao vặt...) và gửi lên **Quản trị viên duyệt** trước khi hiển thị công khai.
- **Tiện ích địa bàn:** Tra cứu CSKV (gọi nhanh), Cơ quan nhà nước, bản đồ trụ nước PCCC và Phản ánh ANTT (liên hệ trực ban, chỉ đường).

## Cấu trúc chính
- `lib/models/ward_info.dart`: Thông tin Phường Linh Xuân & bảng ánh xạ 63 → 18 khu phố.
- `assets/data/quarter_boundaries.json`: Dữ liệu đa giác ranh giới 18 khu phố.
- `lib/features/quarter/`: Danh sách khu phố, chi tiết + bản đồ ranh giới từng khu phố và bản đồ toàn phường.
- `lib/features/community/`: Tab `Thông tin trong phường` (đăng tin kèm ảnh, xem tin đã duyệt).
- `lib/features/admin/`: Quản trị dữ liệu & duyệt bài đăng cộng đồng.
- `firestore.rules`: Quy tắc bảo mật Cloud Firestore.
- `codemagic.yaml` & `.github/workflows/ios_testflight.yml`: Cấu hình build iOS TestFlight.
