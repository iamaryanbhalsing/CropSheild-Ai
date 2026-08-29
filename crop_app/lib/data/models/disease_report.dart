class DiseaseReport {
  final String id;
  final String cropType;
  final String diseaseName;
  final double confidence;
  final String severity; // low, medium, high
  final double? latitude;
  final double? longitude;
  final String? gridId; // Coarse grid cell for privacy
  final DateTime timestamp;
  final bool isSynced;
  final Map<String, dynamic>? metadata;

  const DiseaseReport({
    required this.id,
    required this.cropType,
    required this.diseaseName,
    required this.confidence,
    required this.severity,
    this.latitude,
    this.longitude,
    this.gridId,
    required this.timestamp,
    this.isSynced = false,
    this.metadata,
  });

  /// Creates an anonymized version for submission (removes precise location)
  DiseaseReport anonymized() {
    // Round to ~1km grid for privacy (approx 0.01 degrees)
    final anonymizedLat = latitude != null
        ? (latitude! * 100).roundToDouble() / 100
        : null;
    final anonymizedLon = longitude != null
        ? (longitude! * 100).roundToDouble() / 100
        : null;

    // Generate grid ID from anonymized coordinates
    final gridId = anonymizedLat != null && anonymizedLon != null
        ? '${anonymizedLat.toStringAsFixed(2)}_${anonymizedLon.toStringAsFixed(2)}'
        : null;

    return DiseaseReport(
      id: id,
      cropType: cropType,
      diseaseName: diseaseName,
      confidence: confidence,
      severity: severity,
      latitude: anonymizedLat,
      longitude: anonymizedLon,
      gridId: gridId,
      timestamp: timestamp,
      isSynced: isSynced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cropType': cropType,
      'diseaseName': diseaseName,
      'confidence': confidence,
      'severity': severity,
      'latitude': latitude,
      'longitude': longitude,
      'gridId': gridId,
      'timestamp': timestamp.toIso8601String(),
      'isSynced': isSynced,
      'metadata': metadata,
    };
  }

  factory DiseaseReport.fromMap(Map<String, dynamic> map) {
    return DiseaseReport(
      id: map['id'] ?? '',
      cropType: map['cropType'] ?? '',
      diseaseName: map['diseaseName'] ?? '',
      confidence: (map['confidence'] ?? 0).toDouble(),
      severity: map['severity'] ?? 'low',
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      gridId: map['gridId'],
      timestamp: DateTime.parse(
        map['timestamp'] ?? DateTime.now().toIso8601String(),
      ),
      isSynced: map['isSynced'] ?? false,
      metadata: map['metadata'],
    );
  }

  DiseaseReport copyWith({
    String? id,
    String? cropType,
    String? diseaseName,
    double? confidence,
    String? severity,
    double? latitude,
    double? longitude,
    String? gridId,
    DateTime? timestamp,
    bool? isSynced,
    Map<String, dynamic>? metadata,
  }) {
    return DiseaseReport(
      id: id ?? this.id,
      cropType: cropType ?? this.cropType,
      diseaseName: diseaseName ?? this.diseaseName,
      confidence: confidence ?? this.confidence,
      severity: severity ?? this.severity,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      gridId: gridId ?? this.gridId,
      timestamp: timestamp ?? this.timestamp,
      isSynced: isSynced ?? this.isSynced,
      metadata: metadata ?? this.metadata,
    );
  }
}
