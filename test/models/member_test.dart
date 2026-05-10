import 'package:flutter_application_giapha/models/member.dart';
import 'package:flutter_application_giapha/models/member_relationship.dart';
import 'package:test/test.dart';

void main() {
  group('Member', () {
    test('fromMap và toMap round-trip', () {
      final member = Member(
        id: '1',
        fullName: 'Nguyễn Văn A',
        birthYear: 1965,
        deathYear: 1990,
        gender: 'Nam',
        occupation: 'Kỹ sư',
        relationship: MemberRelationship.cha,
        imagePath: 'http://example.com/photo.jpg',
        notes: 'Ghi chú',
        fatherId: '0',
        motherId: null,
        spouseId: '2',
      );
      final map = member.toMap();
      final restored = Member.fromMap(map);
      expect(restored.id, member.id);
      expect(restored.fullName, member.fullName);
      expect(restored.birthYear, member.birthYear);
      expect(restored.deathYear, member.deathYear);
      expect(restored.fatherId, member.fatherId);
      expect(restored.motherId, member.motherId);
      expect(restored.spouseId, member.spouseId);
    });

    test('copyWith giữ nguyên các field không thay đổi', () {
      final member = Member(
        id: '1',
        fullName: 'Nguyễn Văn A',
        birthYear: 1965,
        deathYear: null,
        gender: 'Nam',
        occupation: 'Kỹ sư',
        relationship: MemberRelationship.cha,
        imagePath: '',
        notes: '',
      );
      final updated = member.copyWith(fullName: 'Nguyễn Văn B');
      expect(updated.id, '1');
      expect(updated.fullName, 'Nguyễn Văn B');
      expect(updated.birthYear, 1965);
    });
  });
}
