import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:go_router/go_router.dart';
import 'package:cropshield_ai/data/local/local_database.dart';
import 'package:cropshield_ai/features/diagnosis/presentation/diagnosis_screen.dart';
import 'package:cropshield_ai/features/history/presentation/history_screen.dart';
import 'package:cropshield_ai/features/heatmap/presentation/heatmap_screen.dart';
import 'package:cropshield_ai/features/settings/presentation/settings_screen.dart';
import 'dart:io';

class TestMainShell extends StatelessWidget {
  final Widget child;
  const TestMainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    int selectedIndex = 0;
    if (location.startsWith('/history')) selectedIndex = 1;
    if (location.startsWith('/heatmap')) selectedIndex = 2;
    if (location.startsWith('/settings')) selectedIndex = 3;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0: context.go('/'); break;
            case 1: context.go('/history'); break;
            case 2: context.go('/heatmap'); break;
            case 3: context.go('/settings'); break;
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.camera_alt_outlined), label: 'Scan'),
          NavigationDestination(icon: Icon(Icons.history_outlined), label: 'History'),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Heatmap'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}

void main() {
  late GoRouter testRouter;
  late LocalDatabaseService mockDb;
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('app_test_hive_');
    Hive.init(tempDir.path);
  });

  setUp(() async {
    mockDb = LocalDatabaseService();
    await mockDb.init();

    testRouter = GoRouter(
      initialLocation: '/',
      routes: [
        ShellRoute(
          builder: (context, state, child) => TestMainShell(child: child),
          routes: [
            GoRoute(path: '/', builder: (context, state) => const DiagnosisScreen()),
            GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),
            GoRoute(path: '/heatmap', builder: (context, state) => const HeatmapScreen()),
            GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
          ],
        ),
      ],
    );
  });

  tearDown(() async {
    try { await mockDb.clearAll(); } catch (_) {}
  });

  tearDownAll(() async {
    await Hive.close();
    try { await tempDir.delete(recursive: true); } catch (_) {}
  });

  Widget buildApp() {
    return ProviderScope(
      overrides: [
        localDatabaseProvider.overrideWithValue(mockDb),
      ],
      child: MaterialApp.router(routerConfig: testRouter),
    );
  }

  group('CropShieldApp Navigation', () {
    testWidgets('should render the home screen', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());
      expect(find.text('CropShield AI'), findsOneWidget);
    });

    testWidgets('should display navigation destinations', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());
      expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
      expect(find.byIcon(Icons.history_outlined), findsOneWidget);
      expect(find.byIcon(Icons.map_outlined), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    });

    testWidgets('should navigate to history tab', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());
      await tester.tap(find.byIcon(Icons.history_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(HistoryScreen), findsOneWidget);
    });

    testWidgets('should navigate to settings tab', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('should navigate to heatmap tab', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());
      await tester.tap(find.byIcon(Icons.map_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(HeatmapScreen), findsOneWidget);
    });

    testWidgets('should have no overflow errors on initial load', (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
