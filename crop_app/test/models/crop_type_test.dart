import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/data/models/crop_type.dart';

void main() {
  group('CropType', () {
    test('should create instance with required fields', () {
      const crop = CropType(
        id: 'rice',
        name: 'Rice',
        icon: '🌾',
        commonDiseases: ['Bacterial Blight', 'Blast'],
      );

      expect(crop.id, 'rice');
      expect(crop.name, 'Rice');
      expect(crop.icon, '🌾');
      expect(crop.commonDiseases, hasLength(2));
      expect(crop.commonDiseases, contains('Bacterial Blight'));
    });

    test('toMap should serialize correctly', () {
      const crop = CropType(
        id: 'wheat',
        name: 'Wheat',
        icon: '🌿',
        commonDiseases: ['Rust', 'Powdery Mildew'],
      );

      final map = crop.toMap();

      expect(map['id'], 'wheat');
      expect(map['name'], 'Wheat');
      expect(map['icon'], '🌿');
      expect(map['commonDiseases'], ['Rust', 'Powdery Mildew']);
    });

    test('fromMap should deserialize correctly', () {
      final map = {
        'id': 'tomato',
        'name': 'Tomato',
        'icon': '🍅',
        'commonDiseases': ['Late Blight', 'Early Blight'],
      };

      final crop = CropType.fromMap(map);

      expect(crop.id, 'tomato');
      expect(crop.name, 'Tomato');
      expect(crop.icon, '🍅');
      expect(crop.commonDiseases, ['Late Blight', 'Early Blight']);
    });

    test('fromMap should handle missing fields gracefully', () {
      final map = <String, dynamic>{};

      final crop = CropType.fromMap(map);

      expect(crop.id, '');
      expect(crop.name, '');
      expect(crop.icon, '');
      expect(crop.commonDiseases, isEmpty);
    });
  });

  group('CropTypes', () {
    test('should have 10 supported crops', () {
      expect(CropTypes.supportedCrops, hasLength(10));
    });

    test('should include all required crops', () {
      final cropIds = CropTypes.supportedCrops.map((c) => c.id).toList();

      expect(cropIds, contains('rice'));
      expect(cropIds, contains('wheat'));
      expect(cropIds, contains('cotton'));
      expect(cropIds, contains('tomato'));
      expect(cropIds, contains('potato'));
      expect(cropIds, contains('chilli'));
      expect(cropIds, contains('sugarcane'));
      expect(cropIds, contains('orange'));
      expect(cropIds, contains('pomegranate'));
      expect(cropIds, contains('maize'));
    });

    test('each crop should have at least 3 common diseases', () {
      for (final crop in CropTypes.supportedCrops) {
        expect(
          crop.commonDiseases.length,
          greaterThanOrEqualTo(3),
          reason: '${crop.name} should have at least 3 common diseases',
        );
      }
    });

    test('each crop should have non-empty name and icon', () {
      for (final crop in CropTypes.supportedCrops) {
        expect(crop.name.isNotEmpty, true, reason: '${crop.id} should have a name');
        expect(crop.icon.isNotEmpty, true, reason: '${crop.id} should have an icon');
      }
    });
  });
}
