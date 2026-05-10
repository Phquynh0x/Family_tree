import 'member_relationship.dart';

class Member {
  final String id;
  final String fullName;
  final int birthYear;
  final int? deathYear;
  final String gender; // 'Nam' or 'Nữ'
  final String occupation;
  final MemberRelationship relationship;
  /// Đường dẫn file ảnh local, hoặc URL (cho seed). Không lưu base64.
  final String imagePath;
  final String notes;
  final String? fatherId;
  final String? motherId;
  final String? spouseId;

  Member({
    required this.id,
    required this.fullName,
    required this.birthYear,
    this.deathYear,
    required this.gender,
    required this.occupation,
    required this.relationship,
    required this.imagePath,
    required this.notes,
    this.fatherId,
    this.motherId,
    this.spouseId,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'birthYear': birthYear,
      'deathYear': deathYear,
      'gender': gender,
      'occupation': occupation,
      'relationship': relationship.toStorage(),
      'imagePath': imagePath, // DB column (migration v3)
      'notes': notes,
      'fatherId': fatherId,
      'motherId': motherId,
      'spouseId': spouseId,
    };
  }

  factory Member.fromMap(Map<String, Object?> map) {
    return Member(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      birthYear: map['birthYear'] as int,
      deathYear: map['deathYear'] as int?,
      gender: map['gender'] as String,
      occupation: map['occupation'] as String,
      relationship: MemberRelationship.fromString(map['relationship'] as String?),
      imagePath: (map['imagePath'] as String? ?? map['imageUrl'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
      fatherId: map['fatherId'] as String?,
      motherId: map['motherId'] as String?,
      spouseId: map['spouseId'] as String?,
    );
  }

  static const _keep = Object();

  Member copyWith({
    Object? id = _keep,
    Object? fullName = _keep,
    Object? birthYear = _keep,
    Object? deathYear = _keep,
    Object? gender = _keep,
    Object? occupation = _keep,
    Object? relationship = _keep,
    Object? imagePath = _keep,
    Object? notes = _keep,
    Object? fatherId = _keep,
    Object? motherId = _keep,
    Object? spouseId = _keep,
  }) {
    return Member(
      id: id == _keep ? this.id : id as String,
      fullName: fullName == _keep ? this.fullName : fullName as String,
      birthYear: birthYear == _keep ? this.birthYear : birthYear as int,
      deathYear: deathYear == _keep ? this.deathYear : deathYear as int?,
      gender: gender == _keep ? this.gender : gender as String,
      occupation: occupation == _keep ? this.occupation : occupation as String,
      relationship: relationship == _keep ? this.relationship : relationship as MemberRelationship,
      imagePath: imagePath == _keep ? this.imagePath : imagePath as String,
      notes: notes == _keep ? this.notes : notes as String,
      fatherId: fatherId == _keep ? this.fatherId : fatherId as String?,
      motherId: motherId == _keep ? this.motherId : motherId as String?,
      spouseId: spouseId == _keep ? this.spouseId : spouseId as String?,
    );
  }
}

