import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/data/models/outbreak_alert.dart';

void main() {
  group('OutbreakAlert', () {
    test('should create instance with required fields', () {
      final alert = OutbreakAlert(
        id: 'alert-1',
        cropType: 'rice',
        diseaseName: 'Blast',
        severity: 'high',
        reportCount: 10,
        lastReported: DateTime(2024, 1, 15, 10, 30),
      );

      expect(alert.id, 'alert-1');
      expect(alert.cropType, 'rice');
      expect(alert.diseaseName, 'Blast');
      expect(alert.severity, 'high');
      expect(alert.reportCount, 10);
      expect(alert.lastReported, DateTime(2024, 1, 15, 10, 30));
      expect(alert.latitude, isNull);
      expect(alert.longitude, isNull);
      expect(alert.gridId, isNull);
      expect(alert.distanceKm, 0);
    });

    test('should create instance with all optional fields', () {
      final alert = OutbreakAlert(
        id: 'alert-2',
        cropType: 'tomato',
        diseaseName: 'Late Blight',
        severity: 'medium',
        reportCount: 5,
        latitude: 20.5937,
        longitude: 78.9629,
        gridId: '20.59_78.96',
        lastReported: DateTime(2024, 1, 15),
        distanceKm: 15.5,
      );

      expect(alert.latitude, 20.5937);
      expect(alert.longitude, 78.9629);
      expect(alert.gridId, '20.59_78.96');
      expect(alert.distanceKm, 15.5);
    });

    test('distanceText should format correctly for meters', () {
      final alert = OutbreakAlert(
        id: 'alert-3',
        cropType: 'wheat',
        diseaseName: 'Rust',
        severity: 'low',
        reportCount: 2,
        lastReported: DateTime(2024, 1, 15),
        distanceKm: 0.5,
      );

      expect(alert.distanceText, '500m away');
    });

    test('distanceText should format correctly for small km', () {
      final alert = OutbreakAlert(
        id: 'alert-4',
        cropType: 'cotton',
        diseaseName: 'Boll Rot',
        severity: 'medium',
        reportCount: 3,
        lastReported: DateTime(2024, 1, 15),
        distanceKm: 5.7,
      );

      expect(alert.distanceText, '5.7km away');
    });

    test('distanceText should format correctly for large km', () {
      final alert = OutbreakAlert(
        id: 'alert-5',
        cropType: 'potato',
        diseaseName: 'Early Blight',
        severity: 'high',
        reportCount: 8,
        lastReported: DateTime(2024, 1, 15),
        distanceKm: 25.3,
      );

      expect(alert.distanceText, '25km away');
    });

    test('isNearby should return true for distance < 10km', () {
      final alert = OutbreakAlert(
        id: 'alert-6',
        cropType: 'maize',
        diseaseName: 'Northern Leaf Blight',
        severity: 'low',
        reportCount: 1,
        lastReported: DateTime(2024, 1, 15),
        distanceKm: 5.0,
      );

      expect(alert.isNearby, true);
    });

    test('isNearby should return false for distance >= 10km', () {
      final alert = OutbreakAlert(
        id: 'alert-7',
        cropType: 'rice',
        diseaseName: 'Bacterial Leaf Blight',
        severity: 'medium',
        reportCount: 4,
        lastReported: DateTime(2024, 1, 15),
        distanceKm: 15.0,
      );

      expect(alert.isNearby, false);
    });

    test('isUrgent should return true for high severity with >= 5 reports', () {
      final alert = OutbreakAlert(
        id: 'alert-8',
        cropType: 'tomato',
        diseaseName: 'Late Blight',
        severity: 'high',
        reportCount: 7,
        lastReported: DateTime(2024, 1, 15),
      );

      expect(alert.isUrgent, true);
    });

    test('isUrgent should return false for high severity with < 5 reports', () {
      final alert = OutbreakAlert(
        id: 'alert-9',
        cropType: 'wheat',
        diseaseName: 'Rust',
        severity: 'high',
        reportCount: 3,
        lastReported: DateTime(2024, 1, 15),
      );

      expect(alert.isUrgent, false);
    });

    test('isUrgent should return false for non-high severity', () {
      final alert = OutbreakAlert(
        id: 'alert-10',
        cropType: 'cotton',
        diseaseName: 'Boll Rot',
        severity: 'medium',
        reportCount: 10,
        lastReported: DateTime(2024, 1, 15),
      );

      expect(alert.isUrgent, false);
    });

    test('toMap should serialize correctly', () {
      final lastReported = DateTime(2024, 1, 15, 10, 30);
      final alert = OutbreakAlert(
        id: 'alert-11',
        cropType: 'potato',
        diseaseName: 'Late Blight',
        severity: 'high',
        reportCount: 12,
        lastReported: lastReported,
        distanceKm: 8.5,
      );

      final map = alert.toMap();

      expect(map['id'], 'alert-11');
      expect(map['cropType'], 'potato');
      expect(map['diseaseName'], 'Late Blight');
      expect(map['severity'], 'high');
      expect(map['reportCount'], 12);
      expect(map['lastReported'], lastReported.toIso8601String());
      expect(map['distanceKm'], 8.5);
    });

    test('fromMap should deserialize correctly', () {
      final lastReported = DateTime(2024, 1, 15);
      final map = {
        'id': 'alert-12',
        'cropType': 'maize',
        'diseaseName': 'Gray Leaf Spot',
        'severity': 'medium',
        'reportCount': 6,
        'latitude': 25.0,
        'longitude': 80.0,
        'gridId': '25.00_80.00',
        'lastReported': lastReported.toIso8601String(),
        'distanceKm': 12.3,
      };

      final alert = OutbreakAlert.fromMap(map);

      expect(alert.id, 'alert-12');
      expect(alert.cropType, 'maize');
      expect(alert.diseaseName, 'Gray Leaf Spot');
      expect(alert.severity, 'medium');
      expect(alert.reportCount, 6);
      expect(alert.latitude, 25.0);
      expect(alert.longitude, 80.0);
      expect(alert.gridId, '25.00_80.00');
      expect(alert.distanceKm, 12.3);
    });

    test('fromMap should handle missing fields gracefully', () {
      final map = <String, dynamic>{
        'id': 'minimal',
      };

      final alert = OutbreakAlert.fromMap(map);

      expect(alert.id, 'minimal');
      expect(alert.cropType, '');
      expect(alert.diseaseName, '');
      expect(alert.severity, 'low');
      expect(alert.reportCount, 0);
      expect(alert.latitude, isNull);
      expect(alert.distanceKm, 0.0);
    });

    test('roundtrip toMap/fromMap preserves data', () {
      final original = OutbreakAlert(
        id: 'roundtrip-id',
        cropType: 'rice',
        diseaseName: 'Blast',
        severity: 'high',
        reportCount: 15,
        latitude: 20.5937,
        longitude: 78.9629,
        gridId: '20.59_78.96',
        lastReported: DateTime(2024, 6, 15, 14, 0),
        distanceKm: 5.5,
      );

      final restored = OutbreakAlert.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.cropType, original.cropType);
      expect(restored.diseaseName, original.diseaseName);
      expect(restored.severity, original.severity);
      expect(restored.reportCount, original.reportCount);
      expect(restored.latitude, original.latitude);
      expect(restored.longitude, original.longitude);
      expect(restored.gridId, original.gridId);
      expect(restored.distanceKm, original.distanceKm);
    });
  });
}
