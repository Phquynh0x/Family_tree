import 'package:flutter_application_giapha/models/member.dart';
import 'package:flutter_application_giapha/models/member_relationship.dart';
import 'package:flutter_application_giapha/services/family_tree_query.dart';
import 'package:test/test.dart';

Member _member({
  required String id,
  required String fullName,
  required int birthYear,
  String? fatherId,
  String? motherId,
  String? spouseId,
}) =>
    Member(
      id: id,
      fullName: fullName,
      birthYear: birthYear,
      gender: 'Nam',
      occupation: '',
      relationship: MemberRelationship.khac,
      imagePath: '',
      notes: '',
      fatherId: fatherId,
      motherId: motherId,
      spouseId: spouseId,
    );

void main() {
  group('FamilyTreeQuery', () {
    test('getChildrenOf trả về con của cha', () {
      final members = [
        _member(id: '1', fullName: 'Cha', birthYear: 1960),
        _member(id: '2', fullName: 'Con1', birthYear: 1990, fatherId: '1'),
        _member(id: '3', fullName: 'Con2', birthYear: 1992, fatherId: '1'),
      ];
      final children = FamilyTreeQuery.getChildrenOf(members, '1');
      expect(children.length, 2);
      expect(children.map((m) => m.id).toList(), containsAll(['2', '3']));
    });

    test('getGeneration trả về 1 cho gốc', () {
      final members = [
        _member(id: '1', fullName: 'Gốc', birthYear: 1930),
      ];
      expect(FamilyTreeQuery.getGeneration(members, '1'), 1);
    });

    test('getGeneration trả về 2 cho con', () {
      final members = [
        _member(id: '1', fullName: 'Gốc', birthYear: 1930),
        _member(id: '2', fullName: 'Con', birthYear: 1960, fatherId: '1'),
      ];
      expect(FamilyTreeQuery.getGeneration(members, '2'), 2);
    });

    test('maxGenerations trả về đúng với cây 3 thế hệ', () {
      final members = [
        _member(id: '1', fullName: 'Ông', birthYear: 1930),
        _member(id: '2', fullName: 'Cha', birthYear: 1960, fatherId: '1'),
        _member(id: '3', fullName: 'Con', birthYear: 1990, fatherId: '2'),
      ];
      expect(FamilyTreeQuery.maxGenerations(members), 3);
    });

    test('countDescendants đếm đúng', () {
      final members = [
        _member(id: '1', fullName: 'Cha', birthYear: 1960),
        _member(id: '2', fullName: 'Con1', birthYear: 1990, fatherId: '1'),
        _member(id: '3', fullName: 'Con2', birthYear: 1992, fatherId: '1'),
      ];
      expect(FamilyTreeQuery.countDescendants(members, '1'), 2);
    });
  });
}
