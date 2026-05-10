import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'injection.dart';
import 'l10n/app_localizations.dart';
import 'providers/app_providers.dart';
import 'models/member.dart';
import 'screens/add_edit_member_screen.dart';
import 'screens/member_detail_screen.dart';
import 'screens/main_shell_screen.dart';
import 'screens/onboarding_screen.dart';
import 'utils/preferences.dart';

Future<void> initializeApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupInjection();
  runApp(const MyApp());
}

void main() => initializeApp();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: appProviders,
      child: MaterialApp(
        title: 'Gia Phả - Cây gia đình',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.teal,
          scaffoldBackgroundColor: const Color(0xFFF4F6F8),
          brightness: Brightness.light,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.teal,
          brightness: Brightness.dark,
        ),
        themeMode: ThemeMode.system,
        home: const _AppRoot(),
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case AddEditMemberScreen.routeName:
              final member = settings.arguments as Member?;
              return MaterialPageRoute(
                builder: (_) => AddEditMemberScreen(member: member),
              );
            case MemberDetailScreen.routeName:
              final id = settings.arguments as String;
              return MaterialPageRoute(
                builder: (_) => MemberDetailScreen(memberId: id),
              );
          }
          return null;
        },
      ),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  bool _checking = true;
  bool _showOnboarding = false;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final done = await isOnboardingDone();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _showOnboarding = !done;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_showOnboarding) {
      return const OnboardingScreen();
    }
    return const MainShellScreen();
  }
}

