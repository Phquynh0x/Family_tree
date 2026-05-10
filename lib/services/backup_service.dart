import 'dart:convert';

import '../models/member.dart';
import '../models/event.dart';
import 'member_database.dart';

/// Service xử lý xuất/nhập backup JSON.
class BackupService {
  final MemberDatabase _db;

  BackupService(this._db);

  /// Xuất dữ liệu ra JSON.
  Future<String> exportToJson(List<Member> members, List<Event> events) async {
    final data = {
      'members': members.map((m) => m.toMap()).toList(),
      'events': events.map((e) => e.toMap()).toList(),
      'exportedAt': DateTime.now().toIso8601String(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Nhập dữ liệu từ JSON. Thay thế toàn bộ dữ liệu hiện tại.
  Future<String> importFromJson(String jsonStr) async {
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;
    final membersList = data['members'] as List<dynamic>? ?? [];
    final eventsList = data['events'] as List<dynamic>? ?? [];

    await _db.clearAll();

    final members = membersList
        .map((m) => Member.fromMap(Map<String, Object?>.from(m as Map)))
        .toList();
    final events = eventsList
        .map((e) => Event.fromMap(Map<String, Object?>.from(e as Map)))
        .toList();

    await _db.insertMembersBatch(members);
    await _db.insertEventsBatch(events);

    return 'Đã nhập ${members.length} thành viên, ${events.length} sự kiện';
  }

  /// Khôi phục chỉ thành viên (dùng cho undo/redo). Giữ nguyên sự kiện.
  Future<void> restoreMembersFromJson(String jsonStr) async {
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;
    final membersList = data['members'] as List<dynamic>? ?? [];
    final members = membersList
        .map((m) => Member.fromMap(Map<String, Object?>.from(m as Map)))
        .toList();
    await _db.clearMembersOnly();
    if (members.isNotEmpty) {
      await _db.insertMembersBatch(members);
    }
  }
}
