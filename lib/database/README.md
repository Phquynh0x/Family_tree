# Database Migrations

## Cấu trúc

- `database_migrations.dart` – Lịch sử version và các bước migration
- `migration_helper.dart` – Hàm hỗ trợ: addColumnIfNotExists, createIndexIfNotExists

## Lịch sử schema

| Version | Mô tả |
|---------|-------|
| 1 | Bảng `members` |
| 2 | Bảng `events` + index `memberId`, `date` |
| 3 | `imageUrl` → `imagePath` (chỉ lưu path, không base64) |

## Thêm migration mới

1. Tăng `currentVersion` trong `database_migrations.dart`
2. Thêm entry vào `_migrations`: `n: _migrationVn`
3. Viết hàm `_migrationVn(Database db)`:

```dart
static Future<void> _migrationV3(Database db) async {
  await MigrationHelper.addColumnIfNotExists(
    db,
    'members',
    'nickname',
    'TEXT',
    defaultClause: "DEFAULT ''",
  );
}
```

4. Cập nhật `onCreate` – không cần sửa, vì nó chạy tất cả migration từ 1 đến currentVersion

## Luồng chạy

- **Cài mới**: `onCreate` → chạy migration 1, 2, ..., currentVersion
- **Nâng cấp**: `onUpgrade` → `DatabaseMigrations.run(db, oldVersion, newVersion)` chạy từng bước
- Mỗi migration chạy trong transaction (commit/rollback)
