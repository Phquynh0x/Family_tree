import 'package:flutter_application_giapha/models/event.dart';
import 'package:test/test.dart';

void main() {
  group('Event', () {
    test('fromMap và toMap round-trip', () {
      final event = Event(
        id: '1',
        memberId: 'm1',
        title: 'Sinh nhật',
        date: DateTime(2025, 5, 15),
        notes: 'Ghi chú',
      );
      final map = event.toMap();
      final restored = Event.fromMap(map);
      expect(restored.id, event.id);
      expect(restored.memberId, event.memberId);
      expect(restored.title, event.title);
      expect(restored.date, event.date);
      expect(restored.notes, event.notes);
    });
  });
}
