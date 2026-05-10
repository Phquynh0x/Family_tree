# Gia Phả - Ứng dụng quản lý gia phả gia đình

Ứng dụng Flutter quản lý gia phả: danh sách thành viên, cây gia phả trực quan, dòng thời gian sự kiện, xuất/nhập backup.

## Tính năng

- **Danh sách thành viên**: Thêm, sửa, xóa, tìm kiếm, lọc (thế hệ/giới tính/trạng thái)
- **Cây gia phả**: Hiển thị theo thế hệ, thu gọn/mở rộng nhánh, zoom, xuất PDF/ảnh
- **Quan hệ gia đình**: Cha, Mẹ, Vợ/Chồng, Con
- **Sự kiện**: Gắn sự kiện cho từng thành viên
- **Dòng thời gian**: Xem sự kiện theo ngày
- **Backup**: Xuất JSON (Share), nhập từ file
- **Undo/Redo**: Hoàn tác thao tác thêm/sửa/xóa
- **Onboarding**: Hướng dẫn lần đầu sử dụng

## Cài đặt

```bash
flutter pub get
flutter run
```

## Chạy test

Unit tests (models, services):

```bash
dart test test/models/ test/services/
```

Widget test:

```bash
flutter test
```

Integration test (thêm/sửa/xóa thành viên):

```bash
flutter test integration_test/
```

## Nền tảng

- Android
- iOS
- Web
- macOS / Windows / Linux

## Cấu trúc dự án

```
lib/
├── main.dart
├── injection.dart       # DI (get_it)
├── models/             # Member, Event, MemberRelationship
├── providers/          # MembersNotifier, EventsNotifier, AppNotifier
├── services/           # MemberDatabase, EventService, BackupService
├── screens/            # Home, Tree, Detail, Add/Edit, Timeline, Onboarding
├── widgets/            # MemberCard, AppConfirmDialog, SkeletonLoading
└── utils/              # app_exceptions, result (Result<T,E>), preferences, image_storage
```

## Lưu trữ

- SQLite (`family_tree.db`) trong thư mục Documents của app
- Xuất backup: Share → lưu Drive/Email trước khi cập nhật app
