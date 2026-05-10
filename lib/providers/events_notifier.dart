import 'package:flutter/foundation.dart';

import '../models/event.dart';
import '../services/event_service.dart';

/// Provider cho sự kiện: todayEvents, getAllEvents, getUpcomingEvents, addEvent.
class EventsNotifier extends ChangeNotifier {
  final EventService _eventService;

  final List<Event> _todayEvents = [];

  EventsNotifier({required EventService eventService})
      : _eventService = eventService;

  List<Event> get todayEvents => List.unmodifiable(_todayEvents);

  Future<void> loadTodayEvents() async {
    _todayEvents
      ..clear()
      ..addAll(await _eventService.getTodayEvents(DateTime.now()));
    notifyListeners();
  }

  Future<List<Event>> getAllEvents() => _eventService.getAllEvents();

  Future<List<Event>> getEventsForMember(String memberId) =>
      _eventService.getEventsForMember(memberId);

  Future<List<Event>> getUpcomingEvents(int days) =>
      _eventService.getUpcomingEvents(days);

  Future<void> addEventForMember({
    required String memberId,
    required String title,
    required DateTime date,
    String? notes,
  }) async {
    await _eventService.addEvent(
      memberId: memberId,
      title: title,
      date: date,
      notes: notes,
    );
    await loadTodayEvents();
  }
}
