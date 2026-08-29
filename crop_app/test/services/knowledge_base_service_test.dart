import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/services/knowledge_base_service.dart';

void main() {
  group('KnowledgeBaseService', () {
    late KnowledgeBaseService service;

    setUp(() {
      service = KnowledgeBaseService();
    });

    test('should initialize as not loaded', () {
      expect(service.isLoaded, isFalse);
    });

    test('getRemedies should return empty list when not loaded', () {
      final remedies = service.getRemedies(
        cropType: 'rice',
        diseaseName: 'Blast',
      );

      expect(remedies, isEmpty);
    });

    test('getPreventionTips should return empty list when not loaded', () {
      final tips = service.getPreventionTips(
        cropType: 'rice',
        diseaseName: 'Blast',
      );

      expect(tips, isEmpty);
    });

    test('getRemedies should return empty for unknown crop', () {
      // Service is not loaded, so this should return empty
      final remedies = service.getRemedies(
        cropType: 'unknown_crop',
        diseaseName: 'Unknown Disease',
      );

      expect(remedies, isEmpty);
    });
  });
}
