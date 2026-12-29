# Hướng dẫn nộp lại `Linh Xuân Info v1.2.1 (Build 5)` lên Google Play Console

Ngoài bản `.aab` đã sửa trong mã nguồn, Google Play xét duyệt đồng thời cả **Trang thông tin trên cửa hàng (Store Listing)** và **Nội dung ứng dụng (App Content / Data Safety)** trên Play Console. Vui lòng thực hiện đúng 5 mục dưới đây trước khi bấm **Gửi bản cập nhật để xét duyệt**:

---

## 1. Tải lên Gói ứng dụng mới (`.aab`)
- Vào **Thử nghiệm / Sản xuất (Production hoặc Closed Testing)** → **Tạo bản phát hành mới**.
- Tải file: `release/v1.2.1/LinhXuanInfo-v1.2.1-b5.aab` (`versionCode: 5`, `versionName: 1.2.1`).

---

## 2. Thay Biểu tượng ứng dụng 512×512 trên CH Play (Bắt buộc)
- Vào **Sự hiện diện trên cửa hàng** → **Trang thông tin chính trên cửa hàng (Main store listing)** → mục **Biểu tượng ứng dụng (App icon)**.
- Tải lên file icon trung tính mới: `release/v1.2.1/store_icon_512x512.png` (không còn quốc kỳ/huy hiệu hành chính để đồng bộ với icon trong bản `.aab`).
- Kiểm tra lại **Ảnh chụp màn hình (Screenshots)** và **Ảnh đồ họa (Feature graphic)** trên CH Play: xóa/thay bất kỳ ảnh nào còn hiển thị huy hiệu tròn có cờ đỏ sao vàng cũ.

---

## 3. Cập nhật Mô tả ngắn & Mô tả đầy đủ trên CH Play (Bắt buộc có Miễn trừ + Nguồn `.gov.vn`)

### Mô tả ngắn (tối đa 80 ký tự):
```text
Cẩm nang cộng đồng độc lập: tra cứu bản đồ 18 khu phố & tiện ích Linh Xuân.
```

### Mô tả đầy đủ (copy nguyên văn dán vào CH Play):
```text
TUYÊN BỐ MIỄN TRỪ TRÁCH NHIỆM (DISCLAIMER):
Linh Xuân Info là ứng dụng tiện ích cộng đồng độc lập do cá nhân phát triển miễn phí phục vụ người dân. Ứng dụng KHÔNG đại diện, KHÔNG trực thuộc, KHÔNG liên kết chính thức và KHÔNG được ủy quyền bởi UBND Phường Linh Xuân, Công an Phường Linh Xuân hay bất kỳ cơ quan nhà nước nào.

NGUỒN THÔNG TIN THAM KHẢO CHÍNH THỨC (.GOV.VN):
Mọi thông tin giới thiệu hành chính, sắp xếp khu phố và hướng dẫn an toàn PCCC trong ứng dụng được tổng hợp từ các cổng thông tin công khai của cơ quan nhà nước:
- Cổng thông tin điện tử Phường Linh Xuân: https://phuonglinhxuan.gov.vn/
- Cổng thông tin điện tử TP. Hồ Chí Minh: https://hochiminhcity.gov.vn/
- Cổng thông tin điện tử Bộ Công an (ANTT & PCCC): https://bocongan.gov.vn/
- Cổng thông tin điện tử Bộ Tư pháp (Văn bản pháp luật): https://moj.gov.vn/
- Cổng thông tin điện tử Chính phủ: https://chinhphu.vn/

TÍNH NĂNG CHÍNH:
• Tra cứu chuyển đổi nhanh 63 khu phố cũ sang 18 khu phố mới tại địa bàn Linh Xuân.
• Xem bản đồ ranh giới trực quan 18 khu phố và vị trí trụ nước PCCC tham khảo.
• Tra cứu nhanh danh bạ công khai (cơ quan hành chính, CSKV, trực ban) và mở chỉ đường trên Google Maps.
• Bảng tin cộng đồng có kiểm duyệt (phòng trọ, rao vặt, việc làm trong khu vực) tích hợp công cụ Báo cáo vi phạm và Chặn người đăng.
```

---

## 4. Đăng tải đường dẫn Chính sách quyền riêng tư (Privacy Policy URL)
- Đăng file `docs/privacy_policy.html` lên GitHub Pages, Firebase Hosting hoặc Google Sites công khai (không yêu cầu đăng nhập).
- Dán URL công khai đó vào **Nội dung ứng dụng (App content)** → **Chính sách quyền riêng tư (Privacy policy)**.

---

## 5. Khai báo mục Nội dung ứng dụng (App Content) trên Play Console
1. **Ứng dụng của chính phủ (Government apps):** Chọn **Không (No)** *(vì đây là tài khoản cá nhân độc lập)*.
2. **An toàn dữ liệu (Data safety):**
   - Ứng dụng có thu thập hoặc chia sẻ bất kỳ loại dữ liệu người dùng bắt buộc nào không? → Chọn **Có (Yes)** *(vì mục Thông tin trong phường cho phép người dùng gửi Tên, SĐT liên hệ, Ảnh và bài viết lên Cloud Firestore)*.
   - Dữ liệu có được mã hóa trong quá trình truyền không? → **Có (Yes)** (HTTPS/TLS của Firebase).
   - Bạn có cung cấp cách để người dùng yêu cầu xóa dữ liệu của họ không? → **Có (Yes)** (điền link trang Chính sách quyền riêng tư mục 4 hoặc mailto hỗ trợ).
   - Các loại dữ liệu tích chọn **Có thu thập (Collected)** — mục đích **Chức năng ứng dụng (App functionality)** — **Không bắt buộc / Tùy chọn (Optional)** (người dùng chỉ nhập khi muốn đăng bài):
     - **Thông tin cá nhân (Personal info):** Tên (*Name*), Số điện thoại (*Phone number*).
     - **Ảnh và video (Photos and videos):** Ảnh (*Photos* — đính kèm bài đăng).
     - **Tin nhắn trong ứng dụng / Nội dung khác do người dùng tạo (*Other user-generated content*):** Nội dung bài đăng cộng đồng.
   - Chia sẻ với bên thứ ba (*Shared*): Chọn **Có** nếu bài đăng công khai hiển thị cho người dùng khác trong ứng dụng (mục đích *App functionality*, không dùng cho quảng cáo).
