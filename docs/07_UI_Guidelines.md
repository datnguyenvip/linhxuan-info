# UI Guidelines - Linh Xuan Smart Map

## Tinh thần thiết kế

Nhanh - Gọn - Dễ hiểu - Dễ sử dụng.

Ứng dụng ưu tiên người dân sử dụng, vì vậy giao diện phải rõ ràng, ít thao tác, chữ dễ đọc, nút dễ bấm.

---

## Tên ứng dụng

Tên chính:

Phường Linh Xuân

Tên phụ:

Linh Xuan Smart Map

---

## Màu sắc

### Primary - Đỏ Linh Xuân

#D32F2F

Dùng cho:

- Logo
- Nút chính
- Header quan trọng
- Cảnh báo nổi bật

### Secondary - Xanh bản đồ

#1976D2

Dùng cho:

- Bản đồ
- Tra cứu
- Liên kết
- Chỉ đường

### Success - Xanh trạng thái tốt

#2E7D32

Dùng cho:

- Bình thường
- Hoàn thành
- Đã xử lý

### Warning - Vàng/cam cảnh báo

#F9A825

Dùng cho:

- Cần kiểm tra
- Đang xử lý
- Cảnh báo nhẹ

### Danger - Đỏ lỗi/hư hỏng

#C62828

Dùng cho:

- Hư hỏng
- Khẩn cấp
- Phản ánh nghiêm trọng

### Background

#F5F7FA

Dùng cho nền chính của app.

---

## Font chữ

Dùng font mặc định của Flutter/Android:

Roboto

Quy tắc:

- Tiêu đề lớn: 24-28px, đậm
- Tiêu đề mục: 18-20px, đậm
- Nội dung: 14-16px
- Ghi chú phụ: 12-13px

---

## Quy tắc giao diện

### 1. Nút phải to, dễ bấm

Chiều cao tối thiểu: 52px

Bo góc: 16px

### 2. Không nhồi quá nhiều chữ

Mỗi màn hình chỉ nên có 1 mục tiêu chính.

### 3. Icon đi kèm chữ

Không dùng icon một mình nếu người dân có thể không hiểu.

Ví dụ đúng:

🚒 Trụ nước chữa cháy

Ví dụ không nên:

🚒

### 4. Luôn có nút quay lại

Người dùng không được bị lạc trong app.

### 5. Màu trạng thái phải thống nhất

- Xanh lá: Bình thường
- Vàng: Cần kiểm tra
- Đỏ: Hư hỏng

---

## Cấu trúc màn hình chính

### Splash Screen

Hiển thị:

- Logo Phường Linh Xuân
- Phường Linh Xuân
- Linh Xuan Smart Map
- Loading

---

### Trang chủ

Hiển thị:

- Logo
- Tên app
- Tra cứu
- Phản ánh
- Tin tức
- Liên hệ
- Thống kê nhanh

---

### Tra cứu

Hiển thị:

- Ô tìm kiếm
- Trụ nước chữa cháy
- Cơ quan nhà nước
- Công an
- Trạm y tế
- Trường học

---

### Trụ nước chữa cháy

Hiển thị:

- Bản đồ
- Danh sách
- Tìm kiếm
- Bộ lọc tình trạng

---

### Chi tiết trụ nước

Hiển thị:

- Mã trụ
- Tình trạng
- Địa chỉ
- Khu phố
- Loại trụ
- Ảnh hiện trường
- Đơn vị quản lý
- Người phụ trách
- Tọa độ
- Chỉ đường

---

## Nguyên tắc sản phẩm

Người dân mở app lên phải trả lời được ngay 3 câu hỏi:

1. Tôi cần tìm gì?
2. Tôi bấm vào đâu?
3. Tôi nhận được thông tin gì?

Nếu một màn hình không trả lời được 3 câu hỏi này, cần thiết kế lại.