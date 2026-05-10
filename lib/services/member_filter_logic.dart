import '../models/member.dart';
import 'family_tree_query.dart';

/// Logic tìm kiếm, lọc và sắp xếp thành viên. Tách khỏi UI để dễ test.
class MemberFilterLogic {
  MemberFilterLogic._();

  /// Tìm kiếm theo query (tên, nghề nghiệp, ghi chú).
  static List<Member> search(
    List<Member> members,
    String query,
  ) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List<Member>.from(members);
    return members
        .where(
          (m) =>
              m.fullName.toLowerCase().contains(q) ||
              m.occupation.toLowerCase().contains(q) ||
              m.notes.toLowerCase().contains(q),
        )
        .toList();
  }

  /// Lọc theo thế hệ, giới tính, trạng thái.
  static List<Member> filter(
    List<Member> allMembers,
    List<Member> input, {
    int? generation,
    String? gender,
    String? status,
  }) {
    var result = input;
    if (generation != null) {
      result = result
          .where(
            (m) =>
                FamilyTreeQuery.getGeneration(allMembers, m.id) == generation,
          )
          .toList();
    }
    if (gender != null) {
      result = result.where((m) => m.gender == gender).toList();
    }
    if (status != null) {
      if (status == 'alive') {
        result = result.where((m) => m.deathYear == null).toList();
      } else if (status == 'deceased') {
        result = result.where((m) => m.deathYear != null).toList();
      }
    }
    return result;
  }

  /// Sắp xếp danh sách.
  static List<Member> sort(
    List<Member> members,
    MemberSortOption option,
  ) {
    final list = List<Member>.from(members);
    switch (option) {
      case MemberSortOption.nameAsc:
        list.sort((a, b) => a.fullName.compareTo(b.fullName));
        break;
      case MemberSortOption.nameDesc:
        list.sort((a, b) => b.fullName.compareTo(a.fullName));
        break;
      case MemberSortOption.birthYearAsc:
        list.sort((a, b) => a.birthYear.compareTo(b.birthYear));
        break;
      case MemberSortOption.birthYearDesc:
        list.sort((a, b) => b.birthYear.compareTo(a.birthYear));
        break;
    }
    return list;
  }

  /// Áp dụng search + filter + sort.
  static List<Member> apply(
    List<Member> allMembers,
    String searchQuery, {
    int? filterGeneration,
    String? filterGender,
    String? filterStatus,
    MemberSortOption sortOption = MemberSortOption.birthYearAsc,
  }) {
    var result = search(allMembers, searchQuery);
    result = filter(
      allMembers,
      result,
      generation: filterGeneration,
      gender: filterGender,
      status: filterStatus,
    );
    return sort(result, sortOption);
  }
}

enum MemberSortOption { nameAsc, nameDesc, birthYearAsc, birthYearDesc }
