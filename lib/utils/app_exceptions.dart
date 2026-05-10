/// Lỗi validation quan hệ gia đình (Cha, Mẹ, Vợ/Chồng)
class MemberRelationException implements Exception {
  final List<String> errors;

  MemberRelationException(this.errors);

  @override
  String toString() => errors.join('\n');
}
