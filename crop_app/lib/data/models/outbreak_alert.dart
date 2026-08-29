class OutbreakAlert {
  final String id;
  final String cropType;
  final String diseaseName;
  final String severity;
  final int reportCount;
  final double? latitude;
  final double? longitude;
  final String? gridId;
  final DateTime lastReported;
  final double distanceKm; // Distance from user (calculated)

  const OutbreakAlert({
    required this.id,
    required this.cropType,
    required this.diseaseName,
    required this.severity,
    required this.reportCount,
    this.latitude,
    this.longitude,
    this.gridId,
    required this.lastReported,
    this.distanceKm = 0,
  });

  /// Returns a human-readable distance string
  String get distanceText {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).round()}m away';
    } else if (distanceKm < 10) {
      return '${distanceKm.toStringAsFixed(1)}km away';
    } else {
      return '${distanceKm.round()}km away';
    }
  }

  /// Returns true if this is a nearby alert (< 10km)
  bool get isNearby => distanceKm < 10;

  /// Returns true if this is an urgent alert (high severity + many reports)
  bool get isUrgent => severity == 'high' && reportCount >= 5;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cropType': cropType,
      'diseaseName': diseaseName,
      'severity': severity,
      'reportCount': reportCount,
      'latitude': latitude,
      'longitude': longitude,
      'gridId': gridId,
      'lastReported': lastReported.toIso8601String(),
      'distanceKm': distanceKm,
    };
  }

  factory OutbreakAlert.fromMap(Map<String, dynamic> map) {
    return OutbreakAlert(
      id: map['id'] ?? '',
      cropType: map['cropType'] ?? '',
      diseaseName: map['diseaseName'] ?? '',
      severity: map['severity'] ?? 'low',
      reportCount: map['reportCount'] ?? 0,
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      gridId: map['gridId'],
      lastReported: DateTime.parse(
        map['lastReported'] ?? DateTime.now().toIso8601String(),
      ),
      distanceKm: (map['distanceKm'] ?? 0).toDouble(),
    );
  }
}
