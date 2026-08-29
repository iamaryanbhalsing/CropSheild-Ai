import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'dart:io';
import 'package:cropshield_ai/features/settings/presentation/settings_screen.dart';
import 'package:cropshield_ai/data/local/local_database.dart';

void main() {
  late LocalDatabaseService localDb;
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('settings_test_hive_');
    Hive.init(tempDir.path);
    localDb = LocalDatabaseService();
    await localDb.init();
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  Widget buildTestWidget() {
    return ProviderScope(
      overrides: [
        localDatabaseProvider.overrideWithValue(localDb),
      ],
      child: const MaterialApp(
        home: SettingsScreen(),
      ),
    );
  }

  group('SettingsScreen', () {
    testWidgets('should render settings screen with title', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('should display language settings', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('App Language'), findsOneWidget);
      expect(find.text('Voice Language'), findsOneWidget);
    });

    testWidgets('should display voice guidance settings', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Test Voice'), findsOneWidget);
      expect(find.text('Auto-play Voice'), findsOneWidget);
    });

    testWidgets('should display display settings', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Dark Mode'), findsOneWidget);
      expect(find.text('Text Size'), findsOneWidget);
    });

    testWidgets('should scroll to show data settings', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());

      final scrollable = find.byType(Scrollable).first;
      final clearHistoryFinder = find.text('Clear Scan History');

      await tester.scrollUntilVisible(
        clearHistoryFinder,
        500.0,
        scrollable: scrollable,
      );

      expect(clearHistoryFinder, findsOneWidget);
      expect(find.text('Offline Mode'), findsOneWidget);
    });

    testWidgets('should scroll to show about section', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());

      final scrollable = find.byType(Scrollable).first;
      final versionFinder = find.text('App Version');

      await tester.scrollUntilVisible(
        versionFinder,
        500.0,
        scrollable: scrollable,
      );

      expect(versionFinder, findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('1.0.0 (Phase 5)'), findsOneWidget);
    });

    testWidgets('should display section headers', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Voice Guidance'), findsOneWidget);
    });

    testWidgets('should scroll to show remaining section headers', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());

      final scrollable = find.byType(Scrollable).first;

      final dataHeaderFinder = find.text('Data & Privacy');
      await tester.scrollUntilVisible(
        dataHeaderFinder,
        500.0,
        scrollable: scrollable,
      );
      expect(dataHeaderFinder, findsOneWidget);

      final aboutHeaderFinder = find.text('About');
      await tester.scrollUntilVisible(
        aboutHeaderFinder,
        500.0,
        scrollable: scrollable,
      );
      expect(aboutHeaderFinder, findsOneWidget);
    });

    testWidgets('should not have overflow errors', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
