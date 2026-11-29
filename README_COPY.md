# Linh Xuan Smart Map - Admin + Firestore patch

Firebase đã được cấu hình theo thông tin hiện tại:

- Android package: `vn.dodacdat.linhxuansmartmap`
- Admin email: `vitridamua@gmail.com`
- Admin UID: `0F6H4oNWPSYkjDEfwnJ4GOaXIFU2`
- Mật khẩu Admin KHÔNG nằm trong mã nguồn.

## 1. Điều kiện đã hoàn thành

Project của bạn hiện đã có:

- `android/app/google-services.json`
- Google Services Gradle plugin
- `firebase_core`
- `firebase_auth`
- `cloud_firestore`
- `Firebase.initializeApp()` trong `lib/main.dart`
- Email/Password Authentication đã bật
- Cloud Firestore đã tạo
- Firestore Rules đã Publish cho UID Admin ở trên

## 2. Copy patch

Copy toàn bộ thư mục `lib` trong gói này vào thư mục `lib` của project:

`E:\App Viet\LinhXuanSmartMap\linhxuan_smart_map\lib`

Chọn Replace/Overwrite khi Windows hỏi.

Các file quan trọng được thêm/sửa gồm:

- `lib/features/info/presentation/screens/information_screen.dart`
- `lib/features/admin/presentation/screens/admin_login_screen.dart`
- `lib/features/admin/presentation/screens/admin_dashboard_screen.dart`
- `lib/features/admin/presentation/screens/admin_hydrants_screen.dart`
- `lib/features/admin/presentation/screens/admin_quarters_screen.dart`
- `lib/features/admin/presentation/screens/admin_government_screen.dart`
- `lib/features/admin/presentation/screens/admin_antt_screen.dart`
- `lib/services/admin_auth_service.dart`
- `lib/services/firestore_data_service.dart`
- `lib/services/hydrant_repository.dart`
- `lib/services/quarter_service.dart`
- các model/màn hình liên quan để dữ liệu người dùng đọc từ Firestore trước và fallback sang asset khi cần.

## 3. Không copy lại main.dart nếu main.dart hiện tại đã có Firebase.initializeApp()

Nếu `lib/main.dart` hiện tại của bạn đã chạy Firebase thành công trên Vivo thì giữ nguyên file hiện tại.

## 4. Chạy app

Trong Terminal tại thư mục project:

```powershell
& "$flutterSdk\bin\flutter.bat" pub get
& "$flutterSdk\bin\flutter.bat" run -d 964bd1dc
```

## 5. Khởi tạo dữ liệu Firestore lần đầu

Trên điện thoại:

1. Mở `Thông tin`.
2. Chọn `Quản trị viên`.
3. Nhập MẬT KHẨU của tài khoản Firebase Admin `vitridamua@gmail.com`.
4. Vào `Quản trị dữ liệu`.
5. Bấm `Khởi tạo dữ liệu ban đầu lên Firebase` đúng MỘT LẦN.

Nút này đưa dữ liệu hiện có trong:

- `assets/data/hydrants.json`
- `assets/data/quarters.json`
- 3 cơ quan nhà nước hiện tại
- thông tin trực ban ANTT hiện tại

lên Firestore.

Sau khi Firestore đã có dữ liệu, nút khởi tạo sẽ từ chối chạy lại để tránh ghi đè ngoài ý muốn.

## 6. Admin có thể sửa gì

### Trụ nước PCCC
- thêm / sửa / xóa
- mã trụ
- tên
- địa chỉ
- khu phố
- loại / tình trạng / ưu tiên
- latitude / longitude
- đơn vị quản lý
- người phụ trách
- số điện thoại
- ghi chú

### Khu phố & CSKV
- thêm / sửa / xóa khu phố
- tên khu phố
- địa chỉ / tọa độ
- thêm / xóa CSKV
- sửa họ tên CSKV
- sửa số điện thoại CSKV

### Cơ quan nhà nước
- thêm / sửa / xóa
- tên
- địa chỉ
- số điện thoại
- tọa độ chỉ đường

### Phản ánh ANTT
- tên đơn vị trực ban
- địa chỉ
- số trực ban
- tọa độ chỉ đường

## 7. Quyền truy cập

Firestore Rules đang theo nguyên tắc:

- mọi người: `read`
- chỉ UID Admin: `create`, `update`, `delete`

Do đó người dùng thường không thể sửa Firestore dù biết cấu trúc collection.

## 8. Lưu ý bảo mật

Email Admin có thể nằm trong APK để app tự điền ngầm. Điều này không phải bí mật.
Mật khẩu không được hard-code và không được chia sẻ.
Quyền ghi còn được Firestore kiểm tra lại bằng UID Admin, nên giao diện Admin không phải lớp bảo vệ duy nhất.
