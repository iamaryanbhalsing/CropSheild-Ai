import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/services/ml_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MLService', () {
    late MLService mlService;

    setUp(() {
      mlService = MLService();
    });

    tearDown(() async {
      await mlService.dispose();
    });

    test('should initialize with model not loaded', () {
      expect(mlService.isModelLoaded, isFalse);
    });

    test('loadModel should set isModelLoaded to true', () async {
      await mlService.loadModel();
      expect(mlService.isModelLoaded, isTrue);
    });

    test('diagnose should throw if model not loaded', () async {
      final fakeBytes = Uint8List.fromList([0, 0, 0, 0]);

      expect(
        () => mlService.diagnose(
          imageBytes: fakeBytes,
          cropType: 'rice',
        ),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('Model not loaded'),
        )),
      );
    });

    test('diagnose should return valid result for each crop type', () async {
      await mlService.loadModel();

      final cropTypes = [
        'rice', 'wheat', 'cotton', 'tomato',
        'potato', 'chilli', 'sugarcane', 'maize',
        'orange', 'pomegranate',
      ];

      for (final cropType in cropTypes) {
        final fakeBytes = Uint8List.fromList([0, 0, 0, 0, 1, 2, 3, 4, 5, 6]);

        final result = await mlService.diagnose(
          imageBytes: fakeBytes,
          cropType: cropType,
        );

        expect(result.cropType, cropType);
        expect(result.diseaseName.isNotEmpty, isTrue);
        expect(result.confidence, greaterThanOrEqualTo(0.0));
        expect(result.confidence, lessThanOrEqualTo(1.0));
        expect(
          result.riskLevel,
          anyOf(equals('low'), equals('medium'), equals('high')),
        );
        expect(result.infectedAreaPercentage, isNotNull);
        expect(result.infectedAreaPercentage, greaterThanOrEqualTo(5.0));
        expect(result.infectedAreaPercentage, lessThanOrEqualTo(50.0));
        expect(result.description, isNotNull);
        expect(result.recommendedRemedies, isNotNull);
      }
    });

    test('diagnose should return different results on multiple calls', () async {
      await mlService.loadModel();

      final fakeBytes = Uint8List.fromList([0, 0, 0, 0, 1, 2, 3, 4, 5, 6]);

      final results = <String>[];
      for (var i = 0; i < 5; i++) {
        final result = await mlService.diagnose(
          imageBytes: fakeBytes,
          cropType: 'tomato',
        );
        results.add(result.diseaseName);
      }

      // At least some results should be different (pseudo-random)
      expect(results.toSet().length, greaterThan(1));
    });

    test('dispose should set isModelLoaded to false', () async {
      await mlService.loadModel();
      expect(mlService.isModelLoaded, isTrue);

      await mlService.dispose();
      expect(mlService.isModelLoaded, isFalse);
    });
  });

  group('MLServiceInterface', () {
    test('MLService should implement MLServiceInterface', () {
      final service = MLService();
      expect(service, isA<MLServiceInterface>());
    });
  });
}
