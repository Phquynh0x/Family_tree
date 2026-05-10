import 'package:flutter_application_giapha/models/member.dart';
import 'package:flutter_application_giapha/models/member_relationship.dart';
import 'package:flutter_application_giapha/services/member_validator.dart';
import 'package:test/test.dart';

void main() {
  group('MemberValidator.validateRelations', () {
    test('trả về rỗng khi member không có quan hệ', () {
      final members = <Member>[];
      final member = Member(
        id: '1',
        fullName: 'A',
        birthYear: 1990,
        gender: 'Nam',
        occupation: '',
        relationship: MemberRelationship.con,
        imagePath: '',
        notes: '',
      );
      final errors = MemberValidator.validateRelations(members, member);
      expect(errors, isEmpty);
    });

    test('báo lỗi khi fatherId trỏ đến chính mình', () {
      final members = <Member>[];
      final member = Member(
        id: '1',
        fullName: 'A',
        birthYear: 1990,
        gender: 'Nam',
        occupation: '',
        relationship: MemberRelationship.con,
        imagePath: '',
        notes: '',
        fatherId: '1',
      );
      final errors = MemberValidator.validateRelations(members, member);
      expect(errors, isNotEmpty);
      expect(errors.any((e) => e.contains('chính mình')), isTrue);
    });

    test('báo lỗi khi fatherId trỏ đến ID không tồn tại', () {
      final members = <Member>[];
      final member = Member(
        id: '1',
        fullName: 'A',
        birthYear: 1990,
        gender: 'Nam',
        occupation: '',
        relationship: MemberRelationship.con,
        imagePath: '',
        notes: '',
        fatherId: 'khong_ton_tai',
      );
      final errors = MemberValidator.validateRelations(members, member);
      expect(errors, isNotEmpty);
      expect(errors.any((e) => e.contains('Cha')), isTrue);
    });

    test('không báo lỗi khi fatherId trỏ đến member có trong danh sách', () {
      final father = Member(
        id: '0',
        fullName: 'Cha',
        birthYear: 1960,
        gender: 'Nam',
        occupation: '',
        relationship: MemberRelationship.cha,
        imagePath: '',
        notes: '',
      );
      final member = Member(
        id: '1',
        fullName: 'Con',
        birthYear: 1990,
        gender: 'Nam',
        occupation: '',
        relationship: MemberRelationship.con,
        imagePath: '',
        notes: '',
        fatherId: '0',
      );
      final errors = MemberValidator.validateRelations([father], member);
      expect(errors, isEmpty);
    });
  });
}
