class DiagnosisResult {
  final String id;
  final String cropType;
  final String diseaseName;
  final double confidence;
  final String riskLevel;
  final DateTime timestamp;
  final String? imagePath;
  final double? infectedAreaPercentage;
  final String? description;
  final List<String>? recommendedRemedies;
  final Map<String, dynamic>? metadata;

  const DiagnosisResult({
    required this.id,
    required this.cropType,
    required this.diseaseName,
    required this.confidence,
    required this.riskLevel,
    required this.timestamp,
    this.imagePath,
    this.infectedAreaPercentage,
    this.description,
    this.recommendedRemedies,
    this.metadata,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cropType': cropType,
      'diseaseName': diseaseName,
      'confidence': confidence,
      'riskLevel': riskLevel,
      'timestamp': timestamp.toIso8601String(),
      'imagePath': imagePath,
      'infectedAreaPercentage': infectedAreaPercentage,
      'description': description,
      'recommendedRemedies': recommendedRemedies,
      'metadata': metadata,
    };
  }

  factory DiagnosisResult.fromMap(Map<String, dynamic> map) {
    return DiagnosisResult(
      id: map['id'] ?? '',
      cropType: map['cropType'] ?? '',
      diseaseName: map['diseaseName'] ?? '',
      confidence: (map['confidence'] ?? 0).toDouble(),
      riskLevel: map['riskLevel'] ?? 'low',
      timestamp: DateTime.parse(map['timestamp'] ?? DateTime.now().toIso8601String()),
      imagePath: map['imagePath'],
      infectedAreaPercentage: map['infectedAreaPercentage']?.toDouble(),
      description: map['description'],
      recommendedRemedies: map['recommendedRemedies'] != null
          ? List<String>.from(map['recommendedRemedies'])
          : null,
      metadata: map['metadata'],
    );
  }
}

enum RiskLevel { low, medium, high }

extension RiskLevelExtension on RiskLevel {
  String get displayName {
    switch (this) {
      case RiskLevel.low:
        return 'Low Risk';
      case RiskLevel.medium:
        return 'Medium Risk';
      case RiskLevel.high:
        return 'High Risk';
    }
  }

  String get description {
    switch (this) {
      case RiskLevel.low:
        return 'No immediate action required';
      case RiskLevel.medium:
        return 'Monitor closely and consider preventive measures';
      case RiskLevel.high:
        return 'Immediate treatment recommended';
    }
  }
}
