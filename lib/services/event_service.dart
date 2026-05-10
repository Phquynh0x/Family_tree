import '../models/event.dart';
import 'member_database.dart';

/// Service xử lý CRUD sự kiện.
/// Không có state, không ChangeNotifier.
class EventService {
  final MemberDatabase _db;

  EventService(this._db);

  Future<List<Event>> getAllEvents() => _db.getAllEvents();

  Future<List<Event>> getTodayEvents(DateTime today) =>
      _db.getTodayEvents(today);

  Future<List<Event>> getEventsForMember(String memberId) =>
      _db.getEventsForMember(memberId);

  Future<List<Event>> getUpcomingEvents(int days) async {
    final all = await _db.getAllEvents();
    final now = DateTime.now();
    final end = now.add(Duration(days: days));
    return all
        .where((e) => e.date.isAfter(now) && e.date.isBefore(end))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<void> addEvent({
    required String memberId,
    required String title,
    required DateTime date,
    String? notes,
  }) async {
    final event = Event(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      memberId: memberId,
      title: title,
      date: date,
      notes: notes,
    );
    await _db.insertEvent(event);
  }

  Future<void> deleteEvent(String id) => _db.deleteEvent(id);
}
