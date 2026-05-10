import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/members_notifier.dart';
import '../providers/events_notifier.dart';
import '../models/event.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  late Future<List<Event>> _eventsFuture;
  bool _futureInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_futureInitialized) {
      _futureInitialized = true;
      _eventsFuture = context.read<EventsNotifier>().getAllEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: FutureBuilder<List<Event>>(
        future: _eventsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final events = snapshot.data ?? [];

          if (events.isEmpty) {
            return const Center(
              child: Text(
                'Chưa có sự kiện nào.\nHãy thêm sự kiện trong chi tiết thành viên.',
                textAlign: TextAlign.center,
              ),
            );
          }

          // Nhóm sự kiện theo năm
          final Map<int, List<Event>> grouped = {};
          for (final e in events) {
            grouped.putIfAbsent(e.date.year, () => []).add(e);
          }
          final years = grouped.keys.toList()..sort();

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 80),
            itemCount: years.length,
            itemBuilder: (context, index) {
              final year = years[index];
              final yearEvents = grouped[year]!..sort((a, b) => a.date.compareTo(b.date));
              return _YearSection(
                year: year,
                events: yearEvents,
              );
            },
          );
        },
      ),
    );
  }
}

class _YearSection extends StatelessWidget {
  final int year;
  final List<Event> events;

  const _YearSection({
    required this.year,
    required this.events,
  });

  @override
  Widget build(BuildContext context) {
    final members = context.read<MembersNotifier>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            year.toString(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        ...events.map((e) {
          final member = members.getById(e.memberId);
          final dateLabel =
              '${e.date.day.toString().padLeft(2, '0')}/${e.date.month.toString().padLeft(2, '0')}';
          final subtitle = member != null ? member.fullName : 'Không rõ thành viên';

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2563EB),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 2,
                    height: 40,
                    color: Colors.grey.shade300,
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              e.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              dateLabel,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: Color(0xFF2563EB),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}

