import 'package:course_lab_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routing/app_routes.dart';
import 'core/storage/cache_store.dart';
import 'core/storage/secure_store.dart';
import 'core/storage/settings_notifier.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/fake_auth_repository.dart';
import 'features/auth/data/http_auth_repository.dart';
import 'features/auth/state/auth_notifier.dart';
import 'features/auth/ui/login_screen.dart';
import 'features/catalogue/data/course_repository.dart';
import 'features/catalogue/data/fake_course_repository.dart';
import 'features/catalogue/data/http_course_repository.dart';
import 'features/catalogue/models/course.dart';
import 'features/catalogue/state/catalogue_notifier.dart';
import 'features/catalogue/ui/catalogue_list_screen.dart';
import 'features/catalogue/ui/course_detail_screen.dart';
import 'features/collection/data/fake_study_plan_repository.dart';
import 'features/collection/data/http_study_plan_repository.dart';
import 'features/collection/data/study_plan_repository.dart';
import 'features/collection/models/study_entry.dart';
import 'features/collection/state/collection_notifier.dart';
import 'features/collection/ui/collection_list_screen.dart';
import 'features/collection/ui/study_entry_form_screen.dart';
import 'features/settings/ui/about_screen.dart';
import 'features/settings/ui/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final settingsNotifier = SettingsNotifier(prefs);
  final secureStore = FlutterSecureStore();
  final cacheStore = CacheStore();

  final AuthRepository authRepo;
  final CourseRepository courseRepo;
  final StudyPlanRepository studyRepo;

  if (Env.useFakes) {
    authRepo = FakeAuthRepository(secureStore);
    courseRepo = FakeCourseRepository(cacheStore: cacheStore);
    studyRepo = FakeStudyPlanRepository();
  } else {
    final client = ApiClient(http.Client(), host: Env.host, secureStore: secureStore);
    authRepo = HttpAuthRepository(client, secureStore);
    courseRepo = HttpCourseRepository(client, cacheStore);
    studyRepo = HttpStudyPlanRepository(client);
  }

  final hasSession = await authRepo.hasSession();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsNotifier),
        ChangeNotifierProvider(
          create: (_) => AuthNotifier(authRepo, initialSignedIn: hasSession),
        ),
        ChangeNotifierProvider(
          create: (_) => CatalogueNotifier(
            courseRepo,
            initialLevel: settingsNotifier.defaultLevel,
          )..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => CollectionNotifier(studyRepo)..load(),
        ),
      ],
      child: CourseApp(initialRoute: hasSession ? AppRoutes.home : AppRoutes.login),
    ),
  );
}

class CourseApp extends StatelessWidget {
  const CourseApp({super.key, required this.initialRoute});
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<SettingsNotifier, bool>((s) => s.isDarkMode);
    return MaterialApp(
      title: 'CourseApp',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: initialRoute,
      onGenerateRoute: (settings) {
        return switch (settings.name) {
          AppRoutes.login => MaterialPageRoute(builder: (_) => const LoginScreen()),
          AppRoutes.home => MaterialPageRoute(builder: (_) => const _HomeShell()),
          AppRoutes.about => MaterialPageRoute(builder: (_) => const AboutScreen()),
          AppRoutes.courseDetail => MaterialPageRoute(
            builder: (_) => CourseDetailScreen(course: settings.arguments as Course),
          ),
          AppRoutes.entryForm => MaterialPageRoute<StudyEntry>(
            builder: (_) => StudyEntryFormScreen(
              initialEntry: settings.arguments as StudyEntry?,
            ),
          ),
          _ => MaterialPageRoute(builder: (_) => const _HomeShell()),
        };
      },
    );
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell();

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {

    final collectionCount = context.select<CollectionNotifier, int>((c) => c.count);

    return Scaffold(
      appBar: AppBar(title: const Text('CourseApp')),
      body: IndexedStack(
        index: _tabIndex,
        children: const [
          CatalogueListScreen(),
          CollectionListScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$collectionCount'),
              child: const Icon(Icons.bookmark_outline),
            ),
            label: 'My Plan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}