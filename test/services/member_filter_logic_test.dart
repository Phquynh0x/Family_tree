import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_giapha/models/member.dart';
import 'package:flutter_application_giapha/models/member_relationship.dart';
import 'package:flutter_application_giapha/services/member_filter_logic.dart';

void main() {
  Member member(String name, int birthYear, {String? gender, int? deathYear}) {
    return Member(
      id: name.hashCode.toString(),
      fullName: name,
      birthYear: birthYear,
      deathYear: deathYear,
      gender: gender ?? 'Nam',
      occupation: 'Test',
      relationship: MemberRelationship.con,
      imagePath: '',
      notes: '',
    );
  }

  group('MemberFilterLogic', () {
    test('search trả về tất cả khi query rỗng', () {
      final list = [member('A', 1990), member('B', 1985)];
      expect(MemberFilterLogic.search(list, ''), hasLength(2));
      expect(MemberFilterLogic.search(list, '   '), hasLength(2));
    });

    test('search tìm theo tên', () {
      final list = [member('Nguyễn Văn A', 1990), member('Trần Thị B', 1985)];
      final result = MemberFilterLogic.search(list, 'nguyễn');
      expect(result, hasLength(1));
      expect(result.first.fullName, 'Nguyễn Văn A');
    });

    test('filter theo giới tính', () {
      final list = [
        member('A', 1990, gender: 'Nam'),
        member('B', 1985, gender: 'Nữ'),
      ];
      final result = MemberFilterLogic.filter(list, list, gender: 'Nữ');
      expect(result, hasLength(1));
      expect(result.first.gender, 'Nữ');
    });

    test('filter theo trạng thái alive', () {
      final list = [
        member('A', 1990),
        member('B', 1950, deathYear: 2020),
      ];
      final result = MemberFilterLogic.filter(list, list, status: 'alive');
      expect(result, hasLength(1));
      expect(result.first.deathYear, isNull);
    });

    test('sort theo tên tăng dần', () {
      final list = [member('Trần', 1990), member('Nguyễn', 1985)];
      final result = MemberFilterLogic.sort(list, MemberSortOption.nameAsc);
      expect(result.first.fullName, 'Nguyễn');
    });

    test('sort theo năm sinh giảm dần', () {
      final list = [member('A', 1990), member('B', 1985)];
      final result = MemberFilterLogic.sort(list, MemberSortOption.birthYearDesc);
      expect(result.first.birthYear, 1990);
    });
  });
}
