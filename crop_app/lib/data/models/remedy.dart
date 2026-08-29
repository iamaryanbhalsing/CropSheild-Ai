class Remedy {
  final String name;
  final String dosage;
  final double applicationRate;
  final String unit;
  final List<String> instructions;
  final List<String>? prevention;
  final bool isOrganic;

  const Remedy({
    required this.name,
    required this.dosage,
    required this.applicationRate,
    required this.unit,
    required this.instructions,
    this.prevention,
    required this.isOrganic,
  });

  factory Remedy.fromMap(Map<String, dynamic> map, {required bool isOrganic}) {
    return Remedy(
      name: map['name'] ?? '',
      dosage: map['dosage'] ?? '',
      applicationRate: (map['applicationRate'] ?? 0).toDouble(),
      unit: map['unit'] ?? '',
      instructions: List<String>.from(map['instructions'] ?? []),
      prevention: map['prevention'] != null
          ? List<String>.from(map['prevention'])
          : null,
      isOrganic: isOrganic,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dosage': dosage,
      'applicationRate': applicationRate,
      'unit': unit,
      'instructions': instructions,
      'prevention': prevention,
      'isOrganic': isOrganic,
    };
  }
}

class DosageCalculation {
  final Remedy remedy;
  final double fieldSizeAcres;
  final double totalDosage;
  final String dosageUnit;

  const DosageCalculation({
    required this.remedy,
    required this.fieldSizeAcres,
    required this.totalDosage,
    required this.dosageUnit,
  });

  String get formattedDosage {
    if (totalDosage >= 1000) {
      return '${(totalDosage / 1000).toStringAsFixed(2)} kg';
    }
    return '${totalDosage.toStringAsFixed(2)} $dosageUnit';
  }
}

class DosageCalculator {
  static DosageCalculation calculate({
    required Remedy remedy,
    required double fieldSizeAcres,
  }) {
    // 1 acre = 4046.86 square meters
    const squareMetersPerAcre = 4046.86;

    final fieldSizeSqMeters = fieldSizeAcres * squareMetersPerAcre;
    final totalDosage = fieldSizeSqMeters * remedy.applicationRate;

    String dosageUnit;
    if (remedy.unit.contains('ml')) {
      dosageUnit = 'ml';
    } else if (remedy.unit.contains('g')) {
      dosageUnit = 'g';
    } else {
      dosageUnit = 'units';
    }

    return DosageCalculation(
      remedy: remedy,
      fieldSizeAcres: fieldSizeAcres,
      totalDosage: totalDosage,
      dosageUnit: dosageUnit,
    );
  }
}
