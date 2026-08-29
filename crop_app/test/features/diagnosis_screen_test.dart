import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cropshield_ai/features/diagnosis/presentation/diagnosis_screen.dart';

void main() {
  Widget buildTestWidget() {
    return ProviderScope(
      child: MaterialApp(
        home: InheritedGoRouter(
          goRouter: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const DiagnosisScreen(),
              ),
              GoRoute(
                path: '/camera',
                builder: (context, state) => const Scaffold(body: Text('Camera')),
              ),
              GoRoute(
                path: '/history',
                builder: (context, state) => const Scaffold(body: Text('History')),
              ),
            ],
          ),
          child: const DiagnosisScreen(),
        ),
      ),
    );
  }

  group('DiagnosisScreen', () {
    testWidgets('should render with app bar title', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('CropShield AI'), findsOneWidget);
    });

    testWidgets('should display hero section', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Detect Early. Treat Precisely.'), findsOneWidget);
      expect(find.text('Point your camera at a crop leaf to diagnose'), findsOneWidget);
    });

    testWidgets('should display quick action cards', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Scan Crop'), findsOneWidget);
      expect(find.text('Weather Advisory'), findsOneWidget);
      expect(find.text('Alerts'), findsOneWidget);
    });

    testWidgets('should scroll to show start diagnosis button', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());

      // Scroll down to find the button at the bottom
      final scrollable = find.byType(Scrollable).first;
      final startDiagFinder = find.text('Start Diagnosis');

      await tester.scrollUntilVisible(
        startDiagFinder,
        500.0,
        scrollable: scrollable,
      );

      expect(startDiagFinder, findsOneWidget);
    });

    testWidgets('should display shield icon', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
    });

    testWidgets('should have no overflow errors', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
