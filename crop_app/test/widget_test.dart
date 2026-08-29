import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:cropshield_ai/app.dart';
import 'package:cropshield_ai/data/local/local_database.dart';
import 'dart:io';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('widget_test_hive_');
    Hive.init(tempDir.path);
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  testWidgets('App renders correctly', (WidgetTester tester) async {
    final localDb = LocalDatabaseService();
    await localDb.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localDatabaseProvider.overrideWithValue(localDb),
        ],
        child: const CropShieldApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CropShield AI'), findsOneWidget);
  });
}
