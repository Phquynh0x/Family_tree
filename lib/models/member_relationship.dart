/// Vai trò quan hệ trong gia đình - chuẩn hóa bằng enum.
enum MemberRelationship {
  cha('Cha'),
  me('Mẹ'),
  con('Con'),
  voChong('Vợ/Chồng'),
  ong('Ông'),
  ba('Bà'),
  chau('Cháu'),
  chat('Chắt'),
  co('Cô'),
  chu('Chú'),
  thim('Thím'),
  conDau('Con dâu'),
  chauDau('Cháu dâu'),
  khac('Khác');

  final String label;

  const MemberRelationship(this.label);

  @override
  String toString() => label;

  /// Parse từ string (DB, JSON). Không khớp thì trả về [khac].
  static MemberRelationship fromString(String? value) {
    if (value == null || value.isEmpty) return MemberRelationship.con;
    final normalized = value.trim();
    for (final e in MemberRelationship.values) {
      if (e.label == normalized) return e;
    }
    return MemberRelationship.khac;
  }

  /// Giá trị lưu DB/JSON (dùng label).
  String toStorage() => label;

  /// Danh sách dùng cho form thêm/sửa (đầy đủ để hỗ trợ sửa thành viên có vai trò bất kỳ).
  static List<MemberRelationship> get formOptions => MemberRelationship.values.toList();
}
