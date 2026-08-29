import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/data/models/disease_report.dart';

void main() {
  group('DiseaseReport', () {
    test('should create instance with required fields', () {
      final report = DiseaseReport(
        id: 'report-1',
        cropType: 'rice',
        diseaseName: 'Blast',
        confidence: 0.85,
        severity: 'high',
        timestamp: DateTime(2024, 1, 15, 10, 30),
      );

      expect(report.id, 'report-1');
      expect(report.cropType, 'rice');
      expect(report.diseaseName, 'Blast');
      expect(report.confidence, 0.85);
      expect(report.severity, 'high');
      expect(report.timestamp, DateTime(2024, 1, 15, 10, 30));
      expect(report.latitude, isNull);
      expect(report.longitude, isNull);
      expect(report.gridId, isNull);
      expect(report.isSynced, false);
      expect(report.metadata, isNull);
    });

    test('should create instance with all optional fields', () {
      final report = DiseaseReport(
        id: 'report-2',
        cropType: 'tomato',
        diseaseName: 'Late Blight',
        confidence: 0.72,
        severity: 'medium',
        latitude: 20.5937,
        longitude: 78.9629,
        gridId: '20.59_78.96',
        timestamp: DateTime(2024, 1, 15),
        isSynced: true,
        metadata: {'source': 'camera'},
      );

      expect(report.latitude, 20.5937);
      expect(report.longitude, 78.9629);
      expect(report.gridId, '20.59_78.96');
      expect(report.isSynced, true);
      expect(report.metadata, {'source': 'camera'});
    });

    test('anonymized should round coordinates to ~1km grid', () {
      final report = DiseaseReport(
        id: 'report-3',
        cropType: 'wheat',
        diseaseName: 'Rust',
        confidence: 0.90,
        severity: 'high',
        latitude: 20.5937,
        longitude: 78.9629,
        timestamp: DateTime(2024, 1, 15),
      );

      final anonymized = report.anonymized();

      expect(anonymized.latitude, 20.59);
      expect(anonymized.longitude, 78.96);
      expect(anonymized.gridId, '20.59_78.96');
      expect(anonymized.id, report.id);
      expect(anonymized.cropType, report.cropType);
    });

    test('anonymized should handle null coordinates', () {
      final report = DiseaseReport(
        id: 'report-4',
        cropType: 'potato',
        diseaseName: 'Early Blight',
        confidence: 0.65,
        severity: 'low',
        timestamp: DateTime(2024, 1, 15),
      );

      final anonymized = report.anonymized();

      expect(anonymized.latitude, isNull);
      expect(anonymized.longitude, isNull);
      expect(anonymized.gridId, isNull);
    });

    test('toMap should serialize correctly', () {
      final timestamp = DateTime(2024, 1, 15, 10, 30);
      final report = DiseaseReport(
        id: 'report-5',
        cropType: 'cotton',
        diseaseName: 'Boll Rot',
        confidence: 0.78,
        severity: 'medium',
        timestamp: timestamp,
        isSynced: true,
      );

      final map = report.toMap();

      expect(map['id'], 'report-5');
      expect(map['cropType'], 'cotton');
      expect(map['diseaseName'], 'Boll Rot');
      expect(map['confidence'], 0.78);
      expect(map['severity'], 'medium');
      expect(map['timestamp'], timestamp.toIso8601String());
      expect(map['isSynced'], true);
    });

    test('fromMap should deserialize correctly', () {
      final timestamp = DateTime(2024, 1, 15);
      final map = {
        'id': 'report-6',
        'cropType': 'maize',
        'diseaseName:': 'Northern Leaf Blight',
        'confidence': 0.82,
        'severity': 'high',
        'latitude': 25.0,
        'longitude': 80.0,
        'gridId': '25.00_80.00',
        'timestamp': timestamp.toIso8601String(),
        'isSynced': false,
      };

      final report = DiseaseReport.fromMap(map);

      expect(report.id, 'report-6');
      expect(report.cropType, 'maize');
      expect(report.confidence, 0.82);
      expect(report.severity, 'high');
      expect(report.latitude, 25.0);
      expect(report.longitude, 80.0);
      expect(report.gridId, '25.00_80.00');
      expect(report.isSynced, false);
    });

    test('fromMap should handle missing fields gracefully', () {
      final map = <String, dynamic>{
        'id': 'minimal',
      };

      final report = DiseaseReport.fromMap(map);

      expect(report.id, 'minimal');
      expect(report.cropType, '');
      expect(report.diseaseName, '');
      expect(report.confidence, 0.0);
      expect(report.severity, 'low');
      expect(report.latitude, isNull);
      expect(report.isSynced, false);
    });

    test('copyWith should create new instance with overrides', () {
      final original = DiseaseReport(
        id: 'report-7',
        cropType: 'rice',
        diseaseName: 'Blast',
        confidence: 0.85,
        severity: 'high',
        timestamp: DateTime(2024, 1, 15),
      );

      final modified = original.copyWith(
        severity: 'medium',
        isSynced: true,
      );

      expect(modified.id, original.id);
      expect(modified.severity, 'medium');
      expect(modified.isSynced, true);
      expect(original.isSynced, false); // Original unchanged
    });

    test('roundtrip toMap/fromMap preserves data', () {
      final original = DiseaseReport(
        id: 'roundtrip-id',
        cropType: 'tomato',
        diseaseName: 'Late Blight',
        confidence: 0.72,
        severity: 'medium',
        latitude: 20.5937,
        longitude: 78.9629,
        gridId: '20.59_78.96',
        timestamp: DateTime(2024, 6, 15, 14, 0),
        isSynced: true,
        metadata: {'source': 'camera'},
      );

      final restored = DiseaseReport.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.cropType, original.cropType);
      expect(restored.diseaseName, original.diseaseName);
      expect(restored.confidence, original.confidence);
      expect(restored.severity, original.severity);
      expect(restored.latitude, original.latitude);
      expect(restored.longitude, original.longitude);
      expect(restored.gridId, original.gridId);
      expect(restored.isSynced, original.isSynced);
    });
  });
}
