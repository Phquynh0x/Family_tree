import 'package:get_it/get_it.dart';

import 'repositories/member_repository.dart';
import 'services/member_database.dart';
import 'services/event_service.dart';
import 'services/backup_service.dart';
import 'providers/members_notifier.dart';
import 'providers/events_notifier.dart';
import 'providers/app_notifier.dart';

final getIt = GetIt.instance;

/// Cấu hình Dependency Injection.
/// Gọi trước runApp() trong main().
Future<void> setupInjection() async {
  // Database - singleton
  getIt.registerLazySingleton<MemberDatabase>(() => MemberDatabase());

  // Repository
  getIt.registerLazySingleton<MemberRepository>(
    () => MemberRepositoryImpl(getIt<MemberDatabase>()),
  );

  // Services - singleton
  getIt.registerLazySingleton<EventService>(
    () => EventService(getIt<MemberDatabase>()),
  );
  getIt.registerLazySingleton<BackupService>(
    () => BackupService(getIt<MemberDatabase>()),
  );

  // Providers theo chức năng
  getIt.registerLazySingleton<EventsNotifier>(
    () => EventsNotifier(eventService: getIt<EventService>()),
  );
  getIt.registerLazySingleton<MembersNotifier>(
    () {
      final members = MembersNotifier(
        repo: getIt<MemberRepository>(),
        eventService: getIt<EventService>(),
        backupService: getIt<BackupService>(),
      );
      members.onDataChanged = () => getIt<EventsNotifier>().loadTodayEvents();
      return members;
    },
  );
  getIt.registerLazySingleton<AppNotifier>(
    () => AppNotifier(
      membersNotifier: getIt<MembersNotifier>(),
      eventsNotifier: getIt<EventsNotifier>(),
    ),
  );
}
