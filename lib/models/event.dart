class Event {
  final String id;
  final String memberId;
  final String title;
  final DateTime date;
  final String? notes;

  Event({
    required this.id,
    required this.memberId,
    required this.title,
    required this.date,
    this.notes,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'memberId': memberId,
      'title': title,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory Event.fromMap(Map<String, Object?> map) {
    return Event(
      id: map['id'] as String,
      memberId: map['memberId'] as String,
      title: map['title'] as String,
      date: DateTime.parse(map['date'] as String),
      notes: map['notes'] as String?,
    );
  }
}

