import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/services/sync_service.dart';
import 'package:cropshield_ai/data/models/disease_report.dart';
import 'package:cropshield_ai/data/models/outbreak_alert.dart';
import 'package:cropshield_ai/data/local/local_database.dart';
import 'package:cropshield_ai/core/network/connectivity_service.dart';

// Manual mock for LocalDatabaseService
class MockLocalDatabaseService implements LocalDatabaseService {
  final Map<String, dynamic> _settings = {};
  final List<Map<String, dynamic>> _scanHistory = [];

  @override
  bool get isInitialized => true;

  @override
  Future<void> init() async {}

  @override
  dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settings[key] ?? defaultValue;
  }

  @override
  Future<void> saveSetting(String key, dynamic value) async {
    _settings[key] = value;
  }

  @override
  Future<void> deleteSetting(String key) async {
    _settings.remove(key);
  }

  @override
  Future<void> saveScanRecord(Map<String, dynamic> record) async {
    _scanHistory.add(record);
  }

  @override
  List<Map<String, dynamic>> getScanHistory({int limit = 50}) {
    return _scanHistory.take(limit).toList();
  }

  @override
  Map<String, dynamic>? getScanRecord(String id) {
    try {
      return _scanHistory.firstWhere((r) => r['id'] == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> deleteScanRecord(String id) async {
    _scanHistory.removeWhere((r) => r['id'] == id);
  }

  @override
  Future<void> clearScanHistory() async {
    _scanHistory.clear();
  }

  @override
  Future<void> cacheWeather(String location, Map<String, dynamic> data) async {}

  @override
  Map<String, dynamic>? getCachedWeather(String location) => null;

  @override
  Future<void> clearWeatherCache() async {}

  @override
  Future<void> clearAll() async {
    _settings.clear();
    _scanHistory.clear();
  }
}

class MockConnectivityService implements ConnectivityService {
  bool _isConnected = false;

  void setConnected(bool connected) => _isConnected = connected;

  @override
  bool get isConnected => _isConnected;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => const Stream.empty();

  @override
  Future<ConnectivityStatus> checkConnectivity() async {
    return _isConnected ? ConnectivityStatus.online : ConnectivityStatus.offline;
  }
}

void main() {
  late MockLocalDatabaseService mockLocalDb;
  late MockConnectivityService mockConnectivity;

  setUp(() {
    mockLocalDb = MockLocalDatabaseService();
    mockConnectivity = MockConnectivityService();
  });

  group('SyncService', () {
    test('getSyncStatus should return correct counts', () async {
      mockConnectivity.setConnected(true);
      final syncService = SyncService(
        localDb: mockLocalDb,
        connectivity: mockConnectivity,
      );

      await mockLocalDb.saveScanRecord({
        'type': 'report',
        'isSynced': true,
      });
      await mockLocalDb.saveScanRecord({
        'type': 'report',
        'isSynced': true,
      });
      await mockLocalDb.saveScanRecord({
        'type': 'report',
        'isSynced': false,
      });
      await mockLocalDb.saveScanRecord({
        'type': 'scan',
        'isSynced': false,
      });

      final status = await syncService.getSyncStatus();

      expect(status['totalReports'], 3);
      expect(status['syncedReports'], 2);
      expect(status['pendingReports'], 1);
      expect(status['isOnline'], true);
    });

    test('getSyncStatus should report offline when disconnected', () async {
      mockConnectivity.setConnected(false);
      final syncService = SyncService(
        localDb: mockLocalDb,
        connectivity: mockConnectivity,
      );

      final status = await syncService.getSyncStatus();
      expect(status['isOnline'], false);
    });

    test('submitReport should save locally when offline', () async {
      mockConnectivity.setConnected(false);
      final syncService = SyncService(
        localDb: mockLocalDb,
        connectivity: mockConnectivity,
      );

      final report = DiseaseReport(
        id: 'test-1',
        cropType: 'rice',
        diseaseName: 'Blast',
        confidence: 0.85,
        severity: 'high',
        latitude: 20.5937,
        longitude: 78.9629,
        timestamp: DateTime(2024, 1, 15),
      );

      final result = await syncService.submitReport(report);

      expect(result, false);
      expect(mockLocalDb.getScanHistory().length, 1);
    });

    test('syncPendingReports should return 0 when offline', () async {
      mockConnectivity.setConnected(false);
      final syncService = SyncService(
        localDb: mockLocalDb,
        connectivity: mockConnectivity,
      );

      final result = await syncService.syncPendingReports();
      expect(result, 0);
    });

    test('getHeatmapData should return empty list on error', () async {
      mockConnectivity.setConnected(true);
      final syncService = SyncService(
        localDb: mockLocalDb,
        connectivity: mockConnectivity,
      );

      final result = await syncService.getHeatmapData();
      expect(result, isEmpty);
    });

    test('getNearbyAlerts should return empty list on error', () async {
      mockConnectivity.setConnected(true);
      final syncService = SyncService(
        localDb: mockLocalDb,
        connectivity: mockConnectivity,
      );

      final result = await syncService.getNearbyAlerts(
        latitude: 20.5937,
        longitude: 78.9629,
      );
      expect(result, isEmpty);
    });

    test('DiseaseReport anonymized should round coordinates', () {
      final report = DiseaseReport(
        id: 'anon-test',
        cropType: 'tomato',
        diseaseName: 'Late Blight',
        confidence: 0.72,
        severity: 'medium',
        latitude: 20.5937,
        longitude: 78.9629,
        timestamp: DateTime(2024, 1, 15),
      );

      final anonymized = report.anonymized();

      expect(anonymized.latitude, 20.59);
      expect(anonymized.longitude, 78.96);
      expect(anonymized.gridId, '20.59_78.96');
    });

    test('DiseaseReport anonymized should handle null coordinates', () {
      final report = DiseaseReport(
        id: 'anon-test-2',
        cropType: 'wheat',
        diseaseName: 'Rust',
        confidence: 0.90,
        severity: 'high',
        timestamp: DateTime(2024, 1, 15),
      );

      final anonymized = report.anonymized();

      expect(anonymized.latitude, isNull);
      expect(anonymized.longitude, isNull);
      expect(anonymized.gridId, isNull);
    });

    test('OutbreakAlert distanceText formats correctly', () {
      expect(
        OutbreakAlert(
          id: 'a', cropType: 'x', diseaseName: 'y', severity: 'low',
          reportCount: 1, lastReported: DateTime.now(), distanceKm: 0.5,
        ).distanceText,
        '500m away',
      );
      expect(
        OutbreakAlert(
          id: 'a', cropType: 'x', diseaseName: 'y', severity: 'low',
          reportCount: 1, lastReported: DateTime.now(), distanceKm: 5.7,
        ).distanceText,
        '5.7km away',
      );
      expect(
        OutbreakAlert(
          id: 'a', cropType: 'x', diseaseName: 'y', severity: 'low',
          reportCount: 1, lastReported: DateTime.now(), distanceKm: 25.3,
        ).distanceText,
        '25km away',
      );
    });

    test('OutbreakAlert isNearby returns true for < 10km', () {
      final alert = OutbreakAlert(
        id: 'near', cropType: 'rice', diseaseName: 'Blast',
        severity: 'low', reportCount: 1,
        lastReported: DateTime.now(), distanceKm: 5.0,
      );
      expect(alert.isNearby, true);
    });

    test('OutbreakAlert isUrgent returns true for high severity + >= 5 reports', () {
      final urgent = OutbreakAlert(
        id: 'urgent', cropType: 'rice', diseaseName: 'Blast',
        severity: 'high', reportCount: 7,
        lastReported: DateTime.now(),
      );
      expect(urgent.isUrgent, true);

      final notUrgent = OutbreakAlert(
        id: 'not-urgent', cropType: 'rice', diseaseName: 'Blast',
        severity: 'high', reportCount: 3,
        lastReported: DateTime.now(),
      );
      expect(notUrgent.isUrgent, false);
    });
  });
}
