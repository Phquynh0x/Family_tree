import 'package:flutter/foundation.dart';

import 'members_notifier.dart';
import 'events_notifier.dart';

/// Provider cho trạng thái app: isLoading, loadError, reload.
/// Điều phối load MembersNotifier và EventsNotifier.
class AppNotifier extends ChangeNotifier {
  final MembersNotifier _membersNotifier;
  final EventsNotifier _eventsNotifier;

  bool isLoading = true;
  String? loadError;

  AppNotifier({
    required MembersNotifier membersNotifier,
    required EventsNotifier eventsNotifier,
  })  : _membersNotifier = membersNotifier,
        _eventsNotifier = eventsNotifier {
    reload();
  }

  Future<void> reload() async {
    isLoading = true;
    loadError = null;
    notifyListeners();

    try {
      await Future.wait([
        _membersNotifier.load(),
        _eventsNotifier.loadTodayEvents(),
      ]);
      isLoading = false;
      loadError = null;
    } catch (e, st) {
      debugPrint('AppNotifier.reload error: $e\n$st');
      loadError = 'Không thể tải dữ liệu: ${e.toString()}';
      isLoading = false;
    }
    notifyListeners();
  }
}
