import '../models/member.dart';
import '../services/member_database.dart';

/// Repository tách data access khỏi business logic.
/// MembersNotifier dùng repository thay vì gọi DB trực tiếp.
abstract class MemberRepository {
  Future<List<Member>> getAllMembers();
  Future<void> insertMember(Member member);
  Future<void> updateMember(Member member);
  Future<void> deleteMember(String id);
  Future<void> insertMembersBatch(List<Member> members);
  Future<void> clearAll();
}

class MemberRepositoryImpl implements MemberRepository {
  final MemberDatabase _db;

  MemberRepositoryImpl(this._db);

  @override
  Future<List<Member>> getAllMembers() => _db.getAllMembers();

  @override
  Future<void> insertMember(Member member) => _db.insertMember(member);

  @override
  Future<void> updateMember(Member member) => _db.updateMember(member);

  @override
  Future<void> deleteMember(String id) => _db.deleteMember(id);

  @override
  Future<void> insertMembersBatch(List<Member> members) =>
      _db.insertMembersBatch(members);

  @override
  Future<void> clearAll() => _db.clearAll();
}
