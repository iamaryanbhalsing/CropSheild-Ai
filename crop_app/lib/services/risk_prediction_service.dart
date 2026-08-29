import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/data/models/weather_data.dart';
import 'package:cropshield_ai/data/models/diagnosis_result.dart';

class RiskPrediction {
  final String overallRisk;
  final double riskScore;
  final String explanation;
  final WeatherData? weather;
  final bool isWeatherBased;
  final List<String> riskFactors;
  final List<String> recommendations;

  const RiskPrediction({
    required this.overallRisk,
    required this.riskScore,
    required this.explanation,
    this.weather,
    required this.isWeatherBased,
    required this.riskFactors,
    required this.recommendations,
  });
}

class RiskPredictionService {
  /// Predicts risk based on diagnosis result and optional weather data.
  /// If no weather data is available, falls back to vision-only risk.
  RiskPrediction predict({
    required DiagnosisResult diagnosisResult,
    WeatherData? weatherData,
  }) {
    final diseaseName = diagnosisResult.diseaseName.toLowerCase();
    final diagnosisConfidence = diagnosisResult.confidence;
    final infectedArea = diagnosisResult.infectedAreaPercentage ?? 0;

    // Base risk from disease detection
    double baseRisk = _calculateBaseRisk(
      diseaseName: diseaseName,
      confidence: diagnosisConfidence,
      infectedArea: infectedArea,
    );

    // Weather modifier
    double weatherModifier = 0;
    if (weatherData != null) {
      weatherModifier = _calculateWeatherModifier(
        diseaseName: diseaseName,
        weather: weatherData,
      );
    }

    // Combined risk score (0.0 to 1.0)
    double combinedRisk = (baseRisk + weatherModifier).clamp(0.0, 1.0);

    // Determine risk level
    String overallRisk;
    if (combinedRisk > 0.7) {
      overallRisk = 'high';
    } else if (combinedRisk > 0.4) {
      overallRisk = 'medium';
    } else {
      overallRisk = 'low';
    }

    // Build explanation
    final explanation = _buildExplanation(
      overallRisk: overallRisk,
      diseaseName: diagnosisResult.diseaseName,
      weather: weatherData,
      isWeatherBased: weatherData != null,
    );

    // Identify risk factors
    final riskFactors = _identifyRiskFactors(
      diseaseName: diseaseName,
      weather: weatherData,
      infectedArea: infectedArea,
    );

    // Generate recommendations
    final recommendations = _generateRecommendations(
      overallRisk: overallRisk,
      diseaseName: diseaseName,
      weather: weatherData,
    );

    return RiskPrediction(
      overallRisk: overallRisk,
      riskScore: combinedRisk,
      explanation: explanation,
      weather: weatherData,
      isWeatherBased: weatherData != null,
      riskFactors: riskFactors,
      recommendations: recommendations,
    );
  }

  double _calculateBaseRisk({
    required String diseaseName,
    required double confidence,
    required double infectedArea,
  }) {
    double risk = 0.0;

    // High-confidence detection increases risk
    risk += confidence * 0.3;

    // Infected area contribution
    if (infectedArea > 30) {
      risk += 0.3;
    } else if (infectedArea > 15) {
      risk += 0.2;
    } else if (infectedArea > 5) {
      risk += 0.1;
    }

    // Disease severity baseline
    final severeDiseases = [
      'bacterial blight',
      'late blight',
      'fusarium wilt',
      'blast',
      'red rot',
      'greening',
      'anthracnose',
      'canker',
    ];
    if (severeDiseases.any((d) => diseaseName.toLowerCase().contains(d))) {
      risk += 0.2;
    }

    return risk.clamp(0.0, 0.7); // Cap base risk at 0.7
  }

  double _calculateWeatherModifier({
    required String diseaseName,
    required WeatherData weather,
  }) {
    double modifier = 0.0;

    // Fungal diseases thrive in warm, humid conditions
    final fungalDiseases = [
      'blast',
      'rust',
      'mildew',
      'blight',
      'spot',
      'rot',
      'anthracnose',
    ];
    final isFungal = fungalDiseases.any((d) => diseaseName.contains(d));

    if (isFungal) {
      // High humidity boosts fungal risk
      if (weather.humidity > 80) {
        modifier += 0.25;
      } else if (weather.humidity > 65) {
        modifier += 0.15;
      } else if (weather.humidity < 40) {
        modifier -= 0.1; // Low humidity reduces fungal risk
      }

      // Warm temperatures boost fungal growth
      if (weather.temperature > 25 && weather.temperature < 35) {
        modifier += 0.15;
      }

      // Rainfall promotes fungal spread
      if (weather.rainfall != null && weather.rainfall! > 5) {
        modifier += 0.15;
      }
    }

    // Bacterial diseases
    final bacterialDiseases = ['bacterial', 'wilt', 'spot'];
    final isBacterial = bacterialDiseases.any((d) => diseaseName.contains(d));

    if (isBacterial) {
      if (weather.humidity > 70) {
        modifier += 0.15;
      }
      if (weather.temperature > 28) {
        modifier += 0.1;
      }
    }

    // Environmental stress
    if (weather.temperature > 40) {
      modifier += 0.1; // Heat stress weakens plants
    }
    if (weather.temperature < 5) {
      modifier += 0.1; // Frost stress
    }

    return modifier.clamp(-0.2, 0.5);
  }

  String _buildExplanation({
    required String overallRisk,
    required String diseaseName,
    WeatherData? weather,
    required bool isWeatherBased,
  }) {
    if (!isWeatherBased) {
      return 'Risk assessment based on disease detection only. '
          'Connect to weather service for enhanced prediction.';
    }

    final weatherData = weather!;
    final parts = <String>[];

    if (overallRisk == 'high') {
      parts.add('HIGH RISK: Environmental conditions strongly favor disease spread.');
    } else if (overallRisk == 'medium') {
      parts.add('MEDIUM RISK: Conditions may promote disease development.');
    } else {
      parts.add('LOW RISK: Current conditions are less favorable for rapid spread.');
    }

    // Weather-specific explanations
    if (weatherData.humidity > 75) {
      parts.add('High humidity (${weatherData.humidity.round()}%) promotes fungal growth.');
    }
    if (weatherData.rainfall != null && weatherData.rainfall! > 5) {
      parts.add('Recent rainfall helps spread pathogens.');
    }
    if (weatherData.temperature > 30 && weatherData.humidity > 70) {
      parts.add('Warm, humid conditions are ideal for disease proliferation.');
    }
    if (weatherData.humidity < 40) {
      parts.add('Low humidity may slow disease spread.');
    }

    return parts.join(' ');
  }

  List<String> _identifyRiskFactors({
    required String diseaseName,
    WeatherData? weather,
    required double infectedArea,
  }) {
    final factors = <String>[];

    if (infectedArea > 20) {
      factors.add('Significant infection area (${infectedArea.round()}%)');
    }

    if (weather != null) {
      if (weather.humidity > 75) {
        factors.add('High humidity (${weather.humidity.round()}%)');
      }
      if (weather.rainfall != null && weather.rainfall! > 5) {
        factors.add('Recent rainfall (${weather.rainfall!.round()}mm)');
      }
      if (weather.temperature > 30 && weather.humidity > 70) {
        factors.add('Warm, humid conditions (${weather.temperature.round()}°C)');
      }
      if (weather.windSpeed != null && weather.windSpeed! > 20) {
        factors.add('Strong winds may spread spores');
      }
    }

    return factors;
  }

  List<String> _generateRecommendations({
    required String overallRisk,
    required String diseaseName,
    WeatherData? weather,
  }) {
    final recommendations = <String>[];

    if (overallRisk == 'high') {
      recommendations.add('Apply treatment immediately');
      recommendations.add('Monitor field daily until controlled');
    } else if (overallRisk == 'medium') {
      recommendations.add('Apply treatment within 24-48 hours');
      recommendations.add('Monitor field every 2-3 days');
    } else {
      recommendations.add('Monitor field weekly');
      recommendations.add('Apply preventive treatment if spreading');
    }

    if (weather != null) {
      if (weather.rainfall != null && weather.rainfall! > 5) {
        recommendations.add('Avoid spraying during rain (treatment washes off)');
      }
      if (weather.humidity > 80) {
        recommendations.add('Improve air circulation between plants');
      }
      if (weather.temperature > 35) {
        recommendations.add('Apply treatments in early morning or evening');
      }
    }

    recommendations.add('Remove and destroy severely infected plant parts');

    return recommendations;
  }
}

final riskPredictionServiceProvider = Provider<RiskPredictionService>((ref) {
  return RiskPredictionService();
});
