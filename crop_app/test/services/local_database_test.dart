import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:cropshield_ai/data/local/local_database.dart';
import 'dart:io';

void main() {
  late LocalDatabaseService db;
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
  });

  setUp(() async {
    db = LocalDatabaseService();
    await db.init();
  });

  tearDown(() async {
    try {
      await db.clearAll();
    } catch (_) {}
  });

  tearDownAll(() async {
    await Hive.close();
    try {
      await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  group('Settings', () {
    test('should save and retrieve a setting', () async {
      await db.saveSetting('theme', 'dark');
      final value = db.getSetting('theme');

      expect(value, 'dark');
    });

    test('should return default value for missing setting', () {
      final value = db.getSetting('missing_key', defaultValue: 'default');

      expect(value, 'default');
    });

    test('should delete a setting', () async {
      await db.saveSetting('test_key', 'test_value');
      await db.deleteSetting('test_key');
      final value = db.getSetting('test_key');

      expect(value, isNull);
    });

    test('should overwrite existing setting', () async {
      await db.saveSetting('key', 'value1');
      await db.saveSetting('key', 'value2');
      final value = db.getSetting('key');

      expect(value, 'value2');
    });
  });

  group('Scan History', () {
    test('should save and retrieve a scan record', () async {
      final record = {
        'cropType': 'rice',
        'diseaseName': 'Blast',
        'confidence': 0.85,
        'riskLevel': 'high',
      };

      await db.saveScanRecord(record);
      final history = db.getScanHistory();

      expect(history, hasLength(1));
      expect(history.first['cropType'], 'rice');
      expect(history.first['diseaseName'], 'Blast');
      expect(history.first['id'], isNotNull);
      expect(history.first['timestamp'], isNotNull);
    });

    test('should retrieve scan history in reverse chronological order', () async {
      await db.saveScanRecord({'cropType': 'rice', 'order': 1});
      await Future.delayed(const Duration(milliseconds: 10));
      await db.saveScanRecord({'cropType': 'wheat', 'order': 2});
      await Future.delayed(const Duration(milliseconds: 10));
      await db.saveScanRecord({'cropType': 'tomato', 'order': 3});

      final history = db.getScanHistory();

      expect(history, hasLength(3));
      expect(history.first['cropType'], 'tomato');
      expect(history.last['cropType'], 'rice');
    });

    test('should respect limit parameter', () async {
      for (var i = 0; i < 10; i++) {
        await db.saveScanRecord({'cropType': 'crop_$i'});
        await Future.delayed(const Duration(milliseconds: 10));
      }

      final history = db.getScanHistory(limit: 5);

      expect(history, hasLength(5));
    });

    test('should delete a scan record', () async {
      await db.saveScanRecord({'cropType': 'rice'});
      final history = db.getScanHistory();
      final id = history.first['id'] as String;

      await db.deleteScanRecord(id);
      final updatedHistory = db.getScanHistory();

      expect(updatedHistory, isEmpty);
    });

    test('should clear all scan history', () async {
      await db.saveScanRecord({'cropType': 'rice'});
      await db.saveScanRecord({'cropType': 'wheat'});

      await db.clearScanHistory();
      final history = db.getScanHistory();

      expect(history, isEmpty);
    });

    test('getScanRecord should return null for non-existent id', () {
      final record = db.getScanRecord('non_existent_id');

      expect(record, isNull);
    });
  });

  group('Weather Cache', () {
    test('should cache and retrieve weather data', () async {
      final weatherData = {
        'temperature': 28.5,
        'humidity': 75,
        'condition': 'sunny',
      };

      await db.cacheWeather('Mumbai', weatherData);
      final cached = db.getCachedWeather('Mumbai');

      expect(cached, isNotNull);
      expect(cached!['temperature'], 28.5);
      expect(cached['humidity'], 75);
      expect(cached['condition'], 'sunny');
      expect(cached['cachedAt'], isNotNull);
    });

    test('should return null for non-existent location', () {
      final cached = db.getCachedWeather('NonExistent');

      expect(cached, isNull);
    });

    test('should clear weather cache', () async {
      await db.cacheWeather('Delhi', {'temp': 30});
      await db.clearWeatherCache();

      final cached = db.getCachedWeather('Delhi');

      expect(cached, isNull);
    });
  });

  group('Clear All', () {
    test('should clear all data', () async {
      await db.saveSetting('theme', 'dark');
      await db.saveScanRecord({'cropType': 'rice'});
      await db.cacheWeather('Mumbai', {'temp': 30});

      await db.clearAll();

      expect(db.getSetting('theme'), isNull);
      expect(db.getScanHistory(), isEmpty);
      expect(db.getCachedWeather('Mumbai'), isNull);
    });
  });
}
