import 'package:sqflite/sqflite.dart';

/// Helper cho các thao tác migration phổ biến.
class MigrationHelper {
  MigrationHelper._();

  /// Thêm cột nếu chưa tồn tại (SQLite không có ADD COLUMN IF NOT EXISTS).
  /// [defaultClause]: ví dụ "DEFAULT ''" hoặc "DEFAULT 0", null = không có default.
  static Future<void> addColumnIfNotExists(
    Database db,
    String table,
    String column,
    String type, {
    String? defaultClause,
  }) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    final exists = columns.any((c) => (c['name'] as String?) == column);
    if (!exists) {
      var sql = 'ALTER TABLE $table ADD COLUMN $column $type';
      if (defaultClause != null) sql += ' $defaultClause';
      await db.execute(sql);
    }
  }

  /// Tạo index nếu chưa tồn tại.
  static Future<void> createIndexIfNotExists(
    Database db,
    String indexName,
    String table,
    String columns, {
    bool unique = false,
  }) async {
    final uniqueStr = unique ? 'UNIQUE ' : '';
    await db.execute(
      'CREATE ${uniqueStr}INDEX IF NOT EXISTS $indexName ON $table ($columns)',
    );
  }

  /// Đổi tên cột (SQLite 3.25.0+). Fallback: tạo bảng mới, copy, drop, rename.
  static Future<void> renameColumn(
    Database db,
    String table,
    String oldName,
    String newName,
  ) async {
    await db.execute(
      'ALTER TABLE $table RENAME COLUMN $oldName TO $newName',
    );
  }
}
