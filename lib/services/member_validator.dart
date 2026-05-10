import '../models/member.dart';
import 'family_tree_query.dart';

/// Kiểm tra quan hệ thành viên hợp lệ.
class MemberValidator {
  MemberValidator._();

  static List<String> validateRelations(List<Member> members, Member member) {
    final errors = <String>[];
    if (member.fatherId != null) {
      if (member.fatherId == member.id) {
        errors.add('Không thể chọn chính mình làm Cha');
      } else if (FamilyTreeQuery.getById(members, member.fatherId!) == null) {
        errors.add('Cha không tồn tại trong danh sách');
      }
    }
    if (member.motherId != null) {
      if (member.motherId == member.id) {
        errors.add('Không thể chọn chính mình làm Mẹ');
      } else if (FamilyTreeQuery.getById(members, member.motherId!) == null) {
        errors.add('Mẹ không tồn tại trong danh sách');
      }
    }
    if (member.spouseId != null) {
      if (member.spouseId == member.id) {
        errors.add('Không thể chọn chính mình làm Vợ/Chồng');
      } else if (FamilyTreeQuery.getById(members, member.spouseId!) == null) {
        errors.add('Vợ/Chồng không tồn tại trong danh sách');
      }
    }
    return errors;
  }
}
