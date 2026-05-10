import 'package:sqflite/sqflite.dart';

import 'migration_helper.dart';

/// Lịch sử schema:
/// - v1: members (..., imageUrl, ...)
/// - v2: events (id, memberId, title, date, notes)
/// - v3: imageUrl → imagePath (chỉ lưu path, không base64)
///
/// Thêm migration mới: tăng currentVersion, thêm entry vào _migrations và viết hàm _migrationVn.

/// Migration đơn lẻ: version + hàm up.
typedef MigrationStep = Future<void> Function(Database db);

/// Lịch sử migration theo version.
/// Mỗi version tương ứng 1 bước migration chạy khi nâng cấp từ version trước.
class DatabaseMigrations {
  DatabaseMigrations._();

  /// Version hiện tại của schema.
  static const int currentVersion = 3;

  /// Map version -> migration step.
  /// Migration[v] chạy khi upgrade từ v-1 lên v.
  static final Map<int, MigrationStep> _migrations = {
    1: _migrationV1,
    2: _migrationV2,
    3: _migrationV3,
  };

  /// Chạy tất cả migration từ [fromVersion] lên [toVersion].
  static Future<void> run(Database db, int fromVersion, int toVersion) async {
    for (var v = fromVersion + 1; v <= toVersion; v++) {
      final step = _migrations[v];
      if (step != null) {
        await db.execute('BEGIN TRANSACTION');
        try {
          await step(db);
          await db.execute('COMMIT');
        } catch (e) {
          await db.execute('ROLLBACK');
          rethrow;
        }
      }
    }
  }

  /// Schema ban đầu (onCreate) = tạo full schema hiện tại.
  static Future<void> onCreate(Database db) async {
    for (var v = 1; v <= currentVersion; v++) {
      final step = _migrations[v];
      if (step != null) await step(db);
    }
  }

  // ─── Migration v1: Bảng members ────────────────────────────────────────

  static Future<void> _migrationV1(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS members(
        id TEXT PRIMARY KEY,
        fullName TEXT NOT NULL,
        birthYear INTEGER NOT NULL,
        deathYear INTEGER,
        gender TEXT NOT NULL,
        occupation TEXT NOT NULL,
        relationship TEXT NOT NULL,
        imagePath TEXT,
        notes TEXT,
        fatherId TEXT,
        motherId TEXT,
        spouseId TEXT
      )
    ''');
  }

  // ─── Migration v2: Bảng events ───────────────────────────────────────────

  static Future<void> _migrationV2(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS events(
        id TEXT PRIMARY KEY,
        memberId TEXT NOT NULL,
        title TEXT NOT NULL,
        date TEXT NOT NULL,
        notes TEXT
      )
    ''');
    await MigrationHelper.createIndexIfNotExists(
      db,
      'idx_events_memberId',
      'events',
      'memberId',
    );
    await MigrationHelper.createIndexIfNotExists(
      db,
      'idx_events_date',
      'events',
      'date',
    );
  }

  // ─── Migration v3: imageUrl → imagePath (chỉ lưu path, không base64) ───────

  static Future<void> _migrationV3(Database db) async {
    await MigrationHelper.addColumnIfNotExists(db, 'members', 'imagePath', 'TEXT');
    final columns = await db.rawQuery('PRAGMA table_info(members)');
    final hasImageUrl = columns.any((c) => (c['name'] as String?) == 'imageUrl');
    if (hasImageUrl) {
      final rows = await db.query('members', columns: ['id', 'imageUrl']);
      for (final row in rows) {
        final id = row['id'] as String?;
        final imageUrl = row['imageUrl'] as String?;
        if (id != null && imageUrl != null && imageUrl.isNotEmpty) {
          await db.update(
            'members',
            {'imagePath': imageUrl},
            where: 'id = ?',
            whereArgs: [id],
          );
        }
      }
    }
  }
}
