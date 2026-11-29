# Linh Xuân Smart Map

**Phiên bản:** 1.0.0

---

# Giới thiệu

Linh Xuân Smart Map là ứng dụng hỗ trợ tra cứu và định vị các trụ nước chữa cháy trên địa bàn Phường Linh Xuân.

Ứng dụng được xây dựng nhằm phục vụ công tác:

- Tra cứu nhanh vị trí trụ nước
- Kiểm tra hiện trạng ngoài thực địa
- Điều hướng bằng Google Maps
- Hỗ trợ cán bộ trong công tác quản lý hạ tầng

---

# Chức năng chính

## Dashboard

- Trang chủ của ứng dụng
- Truy cập nhanh các chức năng

---

## Tra cứu

Cho phép tìm kiếm trụ nước theo:

- Mã trụ
- Địa chỉ
- Khu phố
- Tình trạng

---

## Chi tiết trụ nước

Hiển thị:

- Mã trụ
- Địa chỉ
- Khu phố
- Loại trụ
- Mức ưu tiên
- Tình trạng
- Đơn vị quản lý
- Người phụ trách
- Tọa độ

---

## Bản đồ

- Hiển thị toàn bộ trụ nước trên OpenStreetMap
- Marker Cluster khi thu nhỏ
- Chạm marker để xem nhanh

---

## GPS

- Xác định vị trí hiện tại của người dùng
- Hỗ trợ điều hướng

---

## Google Maps

Có thể:

- Mở vị trí trụ nước
- Chỉ đường từ vị trí hiện tại

---

# Công nghệ sử dụng

- Flutter
- Dart
- OpenStreetMap
- flutter_map
- Google Maps
- Geolocator
- url_launcher

---

# Dữ liệu

Nguồn dữ liệu hiện tại:

Excel

↓

JSON

↓

Ứng dụng

Dữ liệu được lưu tại:

assets/data/hydrants.json

---

# Cấu trúc dự án

```
lib/
features/
models/
services/
assets/
database/
tools/
docs/
release/
```

---

# Build ứng dụng

Cài package

```
flutter pub get
```

Build Debug

```
flutter build apk --debug
```

Build Release

```
flutter build apk --release
```

APK sau khi build:

```
build/app/outputs/flutter-apk/
```

---

# Phiên bản

Hiện tại:

Version 1.0.0

---

# Tác giả

Dự án được phát triển phục vụ công tác quản lý trụ nước chữa cháy trên địa bàn Phường Linh Xuân.

---

# Roadmap

## Version 1.1

- Ảnh thật của từng trụ nước
- Bộ lọc nâng cao
- Trụ nước gần nhất
- Cải thiện giao diện

## Version 2.0

- Đồng bộ dữ liệu
- Quản lý người dùng
- Phản ánh hiện trường
- Quản lý tài sản hạ tầng