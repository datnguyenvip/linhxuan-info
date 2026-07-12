# Migration - Release 0.6.0

## Bước 1
Giải nén gói Release 0.6.0.

## Bước 2
Copy các thư mục/file sau vào project Flutter hiện tại:

```text
lib/features/hydrant
```

Nếu Windows hỏi ghi đè, chọn Replace.

## Bước 3
Mở file:

```text
lib/features/lookup/presentation/screens/search_screen.dart
```

Tìm nơi xử lý khi bấm kết quả trụ nước. Nếu hiện đang mở thẳng chi tiết trụ nước, có thể giữ nguyên.

Để mở danh sách trụ nước từ Dashboard hoặc Tra cứu, thêm navigation:

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => const HydrantListScreen(),
  ),
);
```

và thêm import:

```dart
import 'package:linhxuan_smart_map/features/hydrant/presentation/screens/hydrant_list_screen.dart';
```

## Bước 4
Chạy lại:

```bash
flutter clean
flutter pub get
flutter run -d chrome
```

## Ghi chú
Release này tập trung vào danh sách và bộ lọc trụ nước. Nếu project hiện tại đang khác cấu trúc, gửi ảnh cây thư mục `lib/features` để kiểm tra trước khi copy.
