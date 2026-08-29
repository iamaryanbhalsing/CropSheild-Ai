import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/data/models/disease_report.dart';
import 'package:cropshield_ai/data/models/outbreak_alert.dart';
import 'package:cropshield_ai/data/local/local_database.dart';
import 'package:cropshield_ai/core/network/connectivity_service.dart';
import 'dart:developer' as developer;

class SyncService {
  final Dio _dio;
  final LocalDatabaseService _localDb;
  final ConnectivityService _connectivity;

  SyncService({
    Dio? dio,
    required LocalDatabaseService localDb,
    required ConnectivityService connectivity,
  })  : _dio = dio ?? Dio(),
        _localDb = localDb,
        _connectivity = connectivity;

  /// Submit a disease report to the backend
  Future<bool> submitReport(DiseaseReport report) async {
    try {
      // Create anonymized version
      final anonymized = report.anonymized();

      // Save locally first
      await _localDb.saveScanRecord({
        'type': 'report',
        ...anonymized.toMap(),
        'isSynced': false,
      });

      // Try to sync if online
      if (_connectivity.isConnected) {
        return await _syncReport(anonymized);
      }

      // Will sync later when online
      return false;
    } catch (e) {
      developer.log('Error submitting report: $e', name: 'SyncService');
      return false;
    }
  }

  /// Sync a single report to the backend
  Future<bool> _syncReport(DiseaseReport report) async {
    try {
      final response = await _dio.post(
        '/api/v1/reports',
        data: report.toMap(),
        options: Options(
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 5),
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        developer.log('Report synced: ${report.id}', name: 'SyncService');
        return true;
      }

      return false;
    } catch (e) {
      developer.log('Error syncing report: $e', name: 'SyncService');
      return false;
    }
  }

  /// Sync all pending reports (called when connectivity returns)
  Future<int> syncPendingReports() async {
    if (!_connectivity.isConnected) return 0;

    int syncedCount = 0;

    try {
      // Get all unsynced reports from local DB
      final history = _localDb.getScanHistory(limit: 1000);
      final unsyncedReports = history
          .where((record) =>
              record['type'] == 'report' && record['isSynced'] == false)
          .toList();

      for (final record in unsyncedReports) {
        try {
          final report = DiseaseReport.fromMap(record);
          final success = await _syncReport(report);

          if (success) {
            syncedCount++;
            // Mark as synced in local DB
            await _localDb.saveScanRecord({
              ...record,
              'isSynced': true,
            });
          }
        } catch (e) {
          developer.log('Error syncing individual report: $e',
              name: 'SyncService');
        }
      }

      developer.log('Synced $syncedCount reports', name: 'SyncService');
    } catch (e) {
      developer.log('Error in sync pending reports: $e', name: 'SyncService');
    }

    return syncedCount;
  }

  /// Fetch nearby outbreak alerts
  Future<List<OutbreakAlert>> getNearbyAlerts({
    required double latitude,
    required double longitude,
    double radiusKm = 50,
    String? cropType,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/heatmaps/alerts',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'radius': radiusKm,
          if (cropType != null) 'crop_type': cropType,
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final alerts = (data['alerts'] as List)
            .map((alert) => OutbreakAlert.fromMap(alert))
            .toList();
        return alerts;
      }
    } catch (e) {
      developer.log('Error fetching alerts: $e', name: 'SyncService');
    }

    // Fallback to cached alerts
    return _getCachedAlerts();
  }

  /// Get heatmap data for visualization
  Future<List<Map<String, dynamic>>> getHeatmapData({
    String? cropType,
    String? diseaseName,
    int days = 30,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/heatmaps',
        queryParameters: {
          if (cropType != null) 'crop_type': cropType,
          if (diseaseName != null) 'disease_name': diseaseName,
          'days': days,
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return List<Map<String, dynamic>>.from(data['heatmap'] ?? []);
      }
    } catch (e) {
      developer.log('Error fetching heatmap: $e', name: 'SyncService');
    }

    // Fallback to local data
    return _getLocalHeatmapData();
  }

  /// Cache alerts locally
  Future<void> _cacheAlerts(List<OutbreakAlert> alerts) async {
    final alertData = alerts.map((a) => a.toMap()).toList();
    await _localDb.saveSetting('cached_alerts', alertData);
  }

  /// Get cached alerts
  List<OutbreakAlert> _getCachedAlerts() {
    final cached = _localDb.getSetting('cached_alerts');
    if (cached == null) return [];

    try {
      final alertList = List<Map<String, dynamic>>.from(cached);
      return alertList.map((a) => OutbreakAlert.fromMap(a)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get heatmap data from local reports
  List<Map<String, dynamic>> _getLocalHeatmapData() {
    final history = _localDb.getScanHistory(limit: 500);
    final reports = history.where((r) => r['type'] == 'report').toList();

    // Group by grid cell
    final gridCells = <String, Map<String, dynamic>>{};
    for (final report in reports) {
      final gridId = report['gridId'] ?? 'unknown';
      if (!gridCells.containsKey(gridId)) {
        gridCells[gridId] = {
          'gridId': gridId,
          'latitude': report['latitude'],
          'longitude': report['longitude'],
          'reports': [],
          'count': 0,
        };
      }
      gridCells[gridId]!['reports']!.add(report);
      gridCells[gridId]!['count'] = gridCells[gridId]!['reports'].length;
    }

    return gridCells.values.toList();
  }

  /// Get sync status
  Future<Map<String, dynamic>> getSyncStatus() async {
    final history = _localDb.getScanHistory(limit: 1000);
    final totalReports =
        history.where((r) => r['type'] == 'report').length;
    final syncedReports = history
        .where((r) => r['type'] == 'report' && r['isSynced'] == true)
        .length;
    final pendingReports = totalReports - syncedReports;

    return {
      'totalReports': totalReports,
      'syncedReports': syncedReports,
      'pendingReports': pendingReports,
      'isOnline': _connectivity.isConnected,
    };
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  final localDb = ref.watch(localDatabaseProvider);
  final connectivity = ref.watch(connectivityServiceProvider);
  return SyncService(
    localDb: localDb,
    connectivity: connectivity,
  );
});
