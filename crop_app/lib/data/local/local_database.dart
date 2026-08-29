import 'package:hive/hive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocalDatabaseService {
  static const String _settingsBoxName = 'settings';
  static const String _scanHistoryBoxName = 'scan_history';
  static const String _weatherCacheBoxName = 'weather_cache';

  Box? _settingsBox;
  Box? _scanHistoryBox;
  Box? _weatherCacheBox;

  bool get isInitialized =>
      _settingsBox != null && _scanHistoryBox != null && _weatherCacheBox != null;

  Future<void> init() async {
    try {
      _settingsBox = await Hive.openBox(_settingsBoxName);
    } catch (e) {
      debugPrint('Failed to open settings box: $e');
    }
    try {
      _scanHistoryBox = await Hive.openBox(_scanHistoryBoxName);
    } catch (e) {
      debugPrint('Failed to open scan_history box: $e');
    }
    try {
      _weatherCacheBox = await Hive.openBox(_weatherCacheBoxName);
    } catch (e) {
      debugPrint('Failed to open weather_cache box: $e');
    }
  }

  // Settings
  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox?.put(key, value);
  }

  dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settingsBox?.get(key, defaultValue: defaultValue) ?? defaultValue;
  }

  Future<void> deleteSetting(String key) async {
    await _settingsBox?.delete(key);
  }

  // Scan History
  Future<void> saveScanRecord(Map<String, dynamic> record) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    record['id'] = id;
    record['timestamp'] = DateTime.now().toIso8601String();
    await _scanHistoryBox?.put(id, record);
  }

  List<Map<String, dynamic>> getScanHistory({int limit = 50}) {
    final records = _scanHistoryBox?.values.toList().reversed.toList() ?? [];
    return records.take(limit).map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Map<String, dynamic>? getScanRecord(String id) {
    final record = _scanHistoryBox?.get(id);
    return record != null ? Map<String, dynamic>.from(record) : null;
  }

  Future<void> deleteScanRecord(String id) async {
    await _scanHistoryBox?.delete(id);
  }

  Future<void> clearScanHistory() async {
    await _scanHistoryBox?.clear();
  }

  // Weather Cache
  Future<void> cacheWeather(String location, Map<String, dynamic> data) async {
    data['cachedAt'] = DateTime.now().toIso8601String();
    await _weatherCacheBox?.put(location, data);
  }

  Map<String, dynamic>? getCachedWeather(String location) {
    final cached = _weatherCacheBox?.get(location);
    if (cached == null) return null;

    try {
      final cachedAt = DateTime.parse(cached['cachedAt']);
      final now = DateTime.now();
      final difference = now.difference(cachedAt).inHours;

      // Cache expires after 6 hours
      if (difference > 6) {
        _weatherCacheBox?.delete(location);
        return null;
      }

      return Map<String, dynamic>.from(cached);
    } catch (e) {
      return null;
    }
  }

  Future<void> clearWeatherCache() async {
    await _weatherCacheBox?.clear();
  }

  // Utility
  Future<void> clearAll() async {
    await _settingsBox?.clear();
    await _scanHistoryBox?.clear();
    await _weatherCacheBox?.clear();
  }
}

final localDatabaseProvider = Provider<LocalDatabaseService>((ref) {
  return LocalDatabaseService();
});

final databaseInitProvider = FutureProvider<void>((ref) async {
  final db = ref.watch(localDatabaseProvider);
  await db.init();
});
