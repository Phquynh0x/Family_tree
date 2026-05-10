import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../injection.dart';
import 'members_notifier.dart';
import 'events_notifier.dart';
import 'app_notifier.dart';

/// Cấu hình tất cả Provider theo chức năng.
/// Dùng trong main.dart: MultiProvider(providers: appProviders, child: ...)
List<SingleChildWidget> get appProviders => [
      ChangeNotifierProvider<MembersNotifier>.value(
        value: getIt<MembersNotifier>(),
      ),
      ChangeNotifierProvider<EventsNotifier>.value(
        value: getIt<EventsNotifier>(),
      ),
      ChangeNotifierProvider<AppNotifier>.value(
        value: getIt<AppNotifier>(),
      ),
    ];
