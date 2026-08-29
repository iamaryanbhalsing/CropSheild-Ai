import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/data/models/diagnosis_result.dart';

void main() {
  group('DiagnosisResult', () {
    test('should create instance with required fields', () {
      final result = DiagnosisResult(
        id: 'test-id-1',
        cropType: 'rice',
        diseaseName: 'Blast',
        confidence: 0.85,
        riskLevel: 'high',
        timestamp: DateTime(2024, 1, 15, 10, 30),
      );

      expect(result.id, 'test-id-1');
      expect(result.cropType, 'rice');
      expect(result.diseaseName, 'Blast');
      expect(result.confidence, 0.85);
      expect(result.riskLevel, 'high');
      expect(result.timestamp, DateTime(2024, 1, 15, 10, 30));
      expect(result.imagePath, isNull);
      expect(result.infectedAreaPercentage, isNull);
      expect(result.description, isNull);
      expect(result.recommendedRemedies, isNull);
      expect(result.metadata, isNull);
    });

    test('should create instance with all optional fields', () {
      final result = DiagnosisResult(
        id: 'test-id-2',
        cropType: 'tomato',
        diseaseName: 'Late Blight',
        confidence: 0.72,
        riskLevel: 'medium',
        timestamp: DateTime(2024, 1, 15),
        imagePath: '/path/to/image.jpg',
        infectedAreaPercentage: 25.5,
        description: 'Fungal disease',
        recommendedRemedies: ['Apply fungicide', 'Remove infected parts'],
        metadata: {'source': 'camera'},
      );

      expect(result.imagePath, '/path/to/image.jpg');
      expect(result.infectedAreaPercentage, 25.5);
      expect(result.description, 'Fungal disease');
      expect(result.recommendedRemedies, hasLength(2));
      expect(result.metadata, {'source': 'camera'});
    });

    test('toMap should serialize correctly', () {
      final timestamp = DateTime(2024, 1, 15, 10, 30);
      final result = DiagnosisResult(
        id: 'test-id',
        cropType: 'wheat',
        diseaseName: 'Rust',
        confidence: 0.90,
        riskLevel: 'high',
        timestamp: timestamp,
        infectedAreaPercentage: 15.0,
      );

      final map = result.toMap();

      expect(map['id'], 'test-id');
      expect(map['cropType'], 'wheat');
      expect(map['diseaseName'], 'Rust');
      expect(map['confidence'], 0.90);
      expect(map['riskLevel'], 'high');
      expect(map['timestamp'], timestamp.toIso8601String());
      expect(map['infectedAreaPercentage'], 15.0);
    });

    test('fromMap should deserialize correctly', () {
      final timestamp = DateTime(2024, 1, 15);
      final map = {
        'id': 'test-id',
        'cropType': 'cotton',
        'diseaseName': 'Boll Rot',
        'confidence': 0.78,
        'riskLevel': 'medium',
        'timestamp': timestamp.toIso8601String(),
        'imagePath': '/images/test.jpg',
        'infectedAreaPercentage': 30.0,
        'description': 'Fungal infection',
        'recommendedRemedies': ['Fungicide A', 'Fungicide B'],
      };

      final result = DiagnosisResult.fromMap(map);

      expect(result.id, 'test-id');
      expect(result.cropType, 'cotton');
      expect(result.diseaseName, 'Boll Rot');
      expect(result.confidence, 0.78);
      expect(result.riskLevel, 'medium');
      expect(result.imagePath, '/images/test.jpg');
      expect(result.infectedAreaPercentage, 30.0);
      expect(result.description, 'Fungal infection');
      expect(result.recommendedRemedies, ['Fungicide A', 'Fungicide B']);
    });

    test('fromMap should handle missing fields gracefully', () {
      final map = <String, dynamic>{
        'id': 'minimal',
      };

      final result = DiagnosisResult.fromMap(map);

      expect(result.id, 'minimal');
      expect(result.cropType, '');
      expect(result.diseaseName, '');
      expect(result.confidence, 0.0);
      expect(result.riskLevel, 'low');
      expect(result.imagePath, isNull);
      expect(result.recommendedRemedies, isNull);
    });

    test('roundtrip toMap/fromMap preserves data', () {
      final original = DiagnosisResult(
        id: 'roundtrip-id',
        cropType: 'potato',
        diseaseName: 'Early Blight',
        confidence: 0.65,
        riskLevel: 'medium',
        timestamp: DateTime(2024, 6, 15, 14, 0),
        imagePath: '/path/image.png',
        infectedAreaPercentage: 12.3,
        description: 'Test description',
        recommendedRemedies: ['Remedy 1', 'Remedy 2'],
      );

      final restored = DiagnosisResult.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.cropType, original.cropType);
      expect(restored.diseaseName, original.diseaseName);
      expect(restored.confidence, original.confidence);
      expect(restored.riskLevel, original.riskLevel);
      expect(restored.imagePath, original.imagePath);
      expect(restored.infectedAreaPercentage, original.infectedAreaPercentage);
      expect(restored.description, original.description);
      expect(restored.recommendedRemedies, original.recommendedRemedies);
    });
  });

  group('RiskLevel', () {
    test('displayName returns correct values', () {
      expect(RiskLevel.low.displayName, 'Low Risk');
      expect(RiskLevel.medium.displayName, 'Medium Risk');
      expect(RiskLevel.high.displayName, 'High Risk');
    });

    test('description returns correct values', () {
      expect(RiskLevel.low.description, 'No immediate action required');
      expect(RiskLevel.medium.description, 'Monitor closely and consider preventive measures');
      expect(RiskLevel.high.description, 'Immediate treatment recommended');
    });
  });
}
