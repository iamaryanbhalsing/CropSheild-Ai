class WeatherData {
  final double temperature;
  final double humidity;
  final double? rainfall;
  final double? windSpeed;
  final String condition;
  final String description;
  final DateTime timestamp;
  final String location;
  final double? latitude;
  final double? longitude;

  const WeatherData({
    required this.temperature,
    required this.humidity,
    this.rainfall,
    this.windSpeed,
    required this.condition,
    required this.description,
    required this.timestamp,
    required this.location,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'temperature': temperature,
      'humidity': humidity,
      'rainfall': rainfall,
      'windSpeed': windSpeed,
      'condition': condition,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory WeatherData.fromMap(Map<String, dynamic> map) {
    return WeatherData(
      temperature: (map['temperature'] ?? 0).toDouble(),
      humidity: (map['humidity'] ?? 0).toDouble(),
      rainfall: map['rainfall']?.toDouble(),
      windSpeed: map['windSpeed']?.toDouble(),
      condition: map['condition'] ?? 'unknown',
      description: map['description'] ?? '',
      timestamp: DateTime.parse(
        map['timestamp'] ?? DateTime.now().toIso8601String(),
      ),
      location: map['location'] ?? '',
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
    );
  }

  /// Returns true if weather conditions are favorable for fungal diseases
  bool get isFungalRisk {
    return humidity > 70 && temperature > 20 && temperature < 35;
  }

  /// Returns true if conditions favor bacterial diseases
  bool get isBacterialRisk {
    return humidity > 60 && temperature > 25;
  }

  /// Returns true if conditions are dry (risk of wilt, rust)
  bool get isDryStress {
    return humidity < 40 && temperature > 35;
  }

  /// Overall risk multiplier based on weather (0.0 = no risk, 1.0 = maximum risk)
  double get weatherRiskMultiplier {
    double risk = 0.0;

    // Humidity risk (high humidity = more fungal/bacterial)
    if (humidity > 80) {
      risk += 0.3;
    } else if (humidity > 60) {
      risk += 0.15;
    } else if (humidity < 30) {
      risk += 0.1; // Dry stress
    }

    // Temperature risk
    if (temperature > 35) {
      risk += 0.2; // Heat stress
    } else if (temperature > 25 && temperature < 35) {
      risk += 0.15; // Warm = pathogen-friendly
    } else if (temperature < 10) {
      risk += 0.1; // Cold stress
    }

    // Rainfall risk (wet conditions promote disease)
    if (rainfall != null && rainfall! > 10) {
      risk += 0.2;
    } else if (rainfall != null && rainfall! > 5) {
      risk += 0.1;
    }

    return risk.clamp(0.0, 1.0);
  }
}
