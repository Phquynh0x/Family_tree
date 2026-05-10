import '../models/member.dart';

/// Utility class cho các truy vấn cây gia phả.
/// Pure functions, không state, không phụ thuộc database.
class FamilyTreeQuery {
  FamilyTreeQuery._();

  static List<Member> getChildrenOf(List<Member> members, String parentId) {
    return members
        .where((m) => m.fatherId == parentId || m.motherId == parentId)
        .toList();
  }

  static Member? getById(List<Member> members, String id) {
    try {
      return members.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<Member> getParentsOf(List<Member> members, Member member) {
    final parents = <Member>[];
    if (member.fatherId != null) {
      final f = getById(members, member.fatherId!);
      if (f != null) parents.add(f);
    }
    if (member.motherId != null) {
      final mtr = getById(members, member.motherId!);
      if (mtr != null) parents.add(mtr);
    }
    return parents;
  }

  static Member? getSpouseOf(List<Member> members, Member member) {
    if (member.spouseId == null) return null;
    return getById(members, member.spouseId!);
  }

  static int countDescendants(List<Member> members, String memberId) {
    final children = getChildrenOf(members, memberId);
    var count = children.length;
    for (final c in children) {
      count += countDescendants(members, c.id);
    }
    return count;
  }

  /// Trả về thế hệ của thành viên (1 = gốc, 2 = con, ...). null nếu không xác định.
  static int? getGeneration(List<Member> members, String memberId) {
    final member = getById(members, memberId);
    if (member == null) return null;
    int depthFromRoot(Member m) {
      final parents = getParentsOf(members, m);
      if (parents.isEmpty) return 1;
      var minParentDepth = 999;
      for (final p in parents) {
        final d = depthFromRoot(p);
        if (d < minParentDepth) minParentDepth = d;
      }
      return minParentDepth + 1;
    }
    return depthFromRoot(member);
  }

  static int maxGenerations(List<Member> members) {
    final roots = members
        .where((m) => m.fatherId == null && m.motherId == null)
        .toList();
    if (roots.isEmpty) return members.isEmpty ? 0 : 1;
    int depth(List<Member> m, String id) {
      final children = getChildrenOf(m, id);
      if (children.isEmpty) return 1;
      var maxChild = 0;
      for (final c in children) {
        final d = depth(m, c.id);
        if (d > maxChild) maxChild = d;
      }
      return 1 + maxChild;
    }
    var max = 0;
    for (final r in roots) {
      final d = depth(members, r.id);
      if (d > max) max = d;
    }
    return max;
  }
}
