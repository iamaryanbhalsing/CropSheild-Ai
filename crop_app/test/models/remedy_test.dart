import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/data/models/remedy.dart';

void main() {
  group('Remedy', () {
    test('should create instance with required fields', () {
      const remedy = Remedy(
        name: 'Neem Oil',
        dosage: '5ml per liter',
        applicationRate: 0.005,
        unit: 'ml/sqm',
        instructions: ['Mix with water', 'Spray on leaves'],
        isOrganic: true,
      );

      expect(remedy.name, 'Neem Oil');
      expect(remedy.dosage, '5ml per liter');
      expect(remedy.applicationRate, 0.005);
      expect(remedy.unit, 'ml/sqm');
      expect(remedy.instructions, hasLength(2));
      expect(remedy.isOrganic, isTrue);
      expect(remedy.prevention, isNull);
    });

    test('should create instance with all fields', () {
      const remedy = Remedy(
        name: 'Mancozeb',
        dosage: '2g per liter',
        applicationRate: 0.002,
        unit: 'g/sqm',
        instructions: ['Mix thoroughly', 'Apply in morning'],
        prevention: ['Crop rotation', 'Use resistant varieties'],
        isOrganic: false,
      );

      expect(remedy.prevention, hasLength(2));
      expect(remedy.isOrganic, isFalse);
    });

    test('fromMap should create Remedy correctly', () {
      final map = {
        'name': 'Copper Sulfate',
        'dosage': '3ml per liter',
        'applicationRate': 0.003,
        'unit': 'ml/sqm',
        'instructions': ['Dissolve in water', 'Spray evenly'],
        'prevention': ['Good drainage'],
      };

      final remedy = Remedy.fromMap(map, isOrganic: true);

      expect(remedy.name, 'Copper Sulfate');
      expect(remedy.dosage, '3ml per liter');
      expect(remedy.applicationRate, 0.003);
      expect(remedy.unit, 'ml/sqm');
      expect(remedy.instructions, ['Dissolve in water', 'Spray evenly']);
      expect(remedy.prevention, ['Good drainage']);
      expect(remedy.isOrganic, isTrue);
    });

    test('fromMap should handle missing optional fields', () {
      final map = <String, dynamic>{
        'name': 'Test Remedy',
      };

      final remedy = Remedy.fromMap(map, isOrganic: false);

      expect(remedy.name, 'Test Remedy');
      expect(remedy.dosage, '');
      expect(remedy.applicationRate, 0.0);
      expect(remedy.unit, '');
      expect(remedy.instructions, isEmpty);
      expect(remedy.prevention, isNull);
      expect(remedy.isOrganic, isFalse);
    });

    test('toMap should serialize correctly', () {
      const remedy = Remedy(
        name: 'Test',
        dosage: '1g/L',
        applicationRate: 0.001,
        unit: 'g/sqm',
        instructions: ['Step 1'],
        prevention: ['Prevention 1'],
        isOrganic: true,
      );

      final map = remedy.toMap();

      expect(map['name'], 'Test');
      expect(map['dosage'], '1g/L');
      expect(map['applicationRate'], 0.001);
      expect(map['unit'], 'g/sqm');
      expect(map['instructions'], ['Step 1']);
      expect(map['prevention'], ['Prevention 1']);
      expect(map['isOrganic'], true);
    });
  });

  group('DosageCalculator', () {
    test('should calculate dosage correctly for ml unit', () {
      const remedy = Remedy(
        name: 'Neem Oil',
        dosage: '5ml per liter',
        applicationRate: 0.005,
        unit: 'ml/sqm',
        instructions: [],
        isOrganic: true,
      );

      final calculation = DosageCalculator.calculate(
        remedy: remedy,
        fieldSizeAcres: 1.0,
      );

      expect(calculation.fieldSizeAcres, 1.0);
      expect(calculation.totalDosage, closeTo(20.23, 0.01)); // 4046.86 * 0.005
      expect(calculation.dosageUnit, 'ml');
    });

    test('should calculate dosage correctly for g unit', () {
      const remedy = Remedy(
        name: 'Fungicide',
        dosage: '2g per liter',
        applicationRate: 0.002,
        unit: 'g/sqm',
        instructions: [],
        isOrganic: false,
      );

      final calculation = DosageCalculator.calculate(
        remedy: remedy,
        fieldSizeAcres: 2.0,
      );

      expect(calculation.fieldSizeAcres, 2.0);
      expect(calculation.totalDosage, closeTo(16.19, 0.01)); // 8093.72 * 0.002
      expect(calculation.dosageUnit, 'g');
    });

    test('formattedDosage should format kg for large values', () {
      const remedy = Remedy(
        name: 'Bulk Treatment',
        dosage: '1g per sqm',
        applicationRate: 1.0,
        unit: 'g/sqm',
        instructions: [],
        isOrganic: false,
      );

      final calculation = DosageCalculator.calculate(
        remedy: remedy,
        fieldSizeAcres: 1.0,
      );

      // 4046.86 * 1.0 = 4046.86g > 1000g, so should be kg
      expect(calculation.formattedDosage, contains('kg'));
    });

    test('formattedDosage should format ml/g for small values', () {
      const remedy = Remedy(
        name: 'Light Treatment',
        dosage: '0.5ml per sqm',
        applicationRate: 0.0005,
        unit: 'ml/sqm',
        instructions: [],
        isOrganic: true,
      );

      final calculation = DosageCalculator.calculate(
        remedy: remedy,
        fieldSizeAcres: 1.0,
      );

      // 4046.86 * 0.0005 = 2.02ml < 1000ml, so should be ml
      expect(calculation.formattedDosage, contains('ml'));
    });
  });
}
