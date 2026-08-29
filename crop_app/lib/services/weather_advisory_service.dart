import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/data/models/weather_data.dart';
import 'package:cropshield_ai/data/models/crop_type.dart';
import 'package:cropshield_ai/services/weather_service.dart';
import 'dart:developer' as developer;

class CropWeatherSuggestion {
  final String cropId;
  final String cropName;
  final String cropIcon;
  final String riskLevel; // low, medium, high
  final String riskTitle;
  final String riskDescription;
  final List<String> recommendations;
  final List<String> warnings;
  final String bestAction;

  const CropWeatherSuggestion({
    required this.cropId,
    required this.cropName,
    required this.cropIcon,
    required this.riskLevel,
    required this.riskTitle,
    required this.riskDescription,
    required this.recommendations,
    required this.warnings,
    required this.bestAction,
  });
}

class RegionWeatherSummary {
  final WeatherData weather;
  final String regionName;
  final String overallRisk; // low, medium, high
  final String summary;
  final List<CropWeatherSuggestion> cropSuggestions;
  final List<String> generalAlerts;
  final String farmingTip;

  const RegionWeatherSummary({
    required this.weather,
    required this.regionName,
    required this.overallRisk,
    required this.summary,
    required this.cropSuggestions,
    required this.generalAlerts,
    required this.farmingTip,
  });
}

class WeatherAdvisoryService {
  final WeatherService _weatherService;

  WeatherAdvisoryService({required WeatherService weatherService})
      : _weatherService = weatherService;

  /// Get weather-based crop suggestions for a location
  Future<RegionWeatherSummary?> getRegionalAdvisory({
    required double latitude,
    required double longitude,
    required String regionName,
  }) async {
    try {
      final weather = await _weatherService.getWeather(
        location: regionName,
        latitude: latitude,
        longitude: longitude,
      );

      if (weather == null) return null;

      final suggestions = _generateCropSuggestions(weather);
      final overallRisk = _calculateOverallRisk(suggestions);
      final summary = _generateSummary(weather);
      final alerts = _generateAlerts(weather);
      final tip = _getSeasonalTip(weather);

      return RegionWeatherSummary(
        weather: weather,
        regionName: regionName,
        overallRisk: overallRisk,
        summary: summary,
        cropSuggestions: suggestions,
        generalAlerts: alerts,
        farmingTip: tip,
      );
    } catch (e) {
      developer.log('Error getting advisory: $e', name: 'WeatherAdvisoryService');
      return null;
    }
  }

  /// Generate crop-specific suggestions based on weather
  List<CropWeatherSuggestion> _generateCropSuggestions(WeatherData weather) {
    return CropTypes.supportedCrops.map((crop) {
      return _generateCropSuggestion(crop, weather);
    }).toList();
  }

  CropWeatherSuggestion _generateCropSuggestion(
    CropType crop,
    WeatherData weather,
  ) {
    final temp = weather.temperature ?? 25;
    final humidity = weather.humidity ?? 50;
    final rainfall = weather.rainfall ?? 0;

    // Base risk calculation per crop
    double riskScore = 0;
    final recommendations = <String>[];
    final warnings = <String>[];

    // Temperature-based risks
    if (temp > 35) {
      riskScore += 0.3;
      warnings.add('Extreme heat may cause ${_getHeatStressDisease(crop.id)}');
      recommendations.add('Ensure adequate irrigation during peak hours');
      recommendations.add('Consider shade nets for sensitive crops');
    } else if (temp > 30) {
      riskScore += 0.15;
      recommendations.add('Monitor for heat stress symptoms');
    } else if (temp < 10) {
      riskScore += 0.2;
      warnings.add('Cold stress may weaken plant defense against ${_getColdDisease(crop.id)}');
      recommendations.add('Cover sensitive crops during cold nights');
    }

    // Humidity-based risks
    if (humidity > 80) {
      riskScore += 0.35;
      warnings.add('High humidity increases ${_getFungalDisease(crop.id)} risk');
      recommendations.add('Improve air circulation between plants');
      recommendations.add('Avoid overhead irrigation');
      recommendations.add('Apply preventive fungicide if available');
    } else if (humidity > 60) {
      riskScore += 0.15;
      recommendations.add('Monitor for early fungal symptoms');
    }

    // Rainfall-based risks
    if (rainfall > 10) {
      riskScore += 0.25;
      warnings.add('Heavy rain may spread ${_getBacterialDisease(crop.id)}');
      recommendations.add('Ensure proper field drainage');
      recommendations.add('Delay any chemical spray application');
    } else if (rainfall > 5) {
      riskScore += 0.1;
      recommendations.add('Check drainage channels');
    }

    // Crop-specific optimal conditions
    final optimal = _getOptimalConditions(crop.id);
    if (temp >= optimal.tempMin && temp <= optimal.tempMax &&
        humidity >= optimal.humidityMin && humidity <= optimal.humidityMax) {
      riskScore = (riskScore * 0.7).clamp(0, 1); // Reduce risk in optimal conditions
      recommendations.add('Current conditions are favorable for ${crop.name}');
    }

    // Determine risk level
    String riskLevel;
    String riskTitle;
    if (riskScore >= 0.6) {
      riskLevel = 'high';
      riskTitle = 'High Risk - Act Now';
    } else if (riskScore >= 0.3) {
      riskLevel = 'medium';
      riskTitle = 'Medium Risk - Monitor';
    } else {
      riskLevel = 'low';
      riskTitle = 'Low Risk - Good Conditions';
    }

    // Default recommendations
    if (recommendations.isEmpty) {
      recommendations.add('Conditions are generally favorable');
      recommendations.add('Continue regular monitoring');
    }

    final bestAction = _getBestAction(crop.id, riskLevel, weather);

    return CropWeatherSuggestion(
      cropId: crop.id,
      cropName: crop.name,
      cropIcon: crop.icon,
      riskLevel: riskLevel,
      riskTitle: riskTitle,
      riskDescription: _getCropRiskDescription(crop.id, weather),
      recommendations: recommendations,
      warnings: warnings,
      bestAction: bestAction,
    );
  }

  String _getFungalDisease(String cropId) {
    switch (cropId) {
      case 'rice': return 'Blast and Sheath Blight';
      case 'wheat': return 'Rust and Powdery Mildew';
      case 'cotton': return 'Boll Rot';
      case 'tomato': return 'Late Blight';
      case 'potato': return 'Late Blight';
      case 'chilli': return 'Anthracnose';
      case 'sugarcane': return 'Red Rot';
      case 'maize': return 'Downy Mildew';
      case 'orange': return 'Black Spot and Alternaria';
      case 'pomegranate': return 'Anthracnose and Cercospora Fruit Spot';
      default: return 'fungal infections';
    }
  }

  String _getBacterialDisease(String cropId) {
    switch (cropId) {
      case 'rice': return 'Bacterial Blight';
      case 'wheat': return 'Bacterial Leaf Streak';
      case 'cotton': return 'Bacterial Blight';
      case 'tomato': return 'Bacterial Spot';
      case 'potato': return 'Bacterial Wilt';
      case 'chilli': return 'Bacterial Leaf Spot';
      case 'sugarcane': return 'Bacterial Leaf Scorch';
      case 'maize': return 'Bacterial Leaf Blight';
      case 'orange': return 'Canker and Greening';
      case 'pomegranate': return 'Bacterial Blight';
      default: return 'bacterial infections';
    }
  }

  String _getHeatStressDisease(String cropId) {
    switch (cropId) {
      case 'rice': return 'heat-induced sterility';
      case 'wheat': return 'terminal heat stress';
      case 'tomato': return 'blossom drop';
      case 'chilli': return 'sunscald';
      case 'orange': return 'fruit sunburn';
      case 'pomegranate': return 'fruit cracking';
      default: return 'heat stress';
    }
  }

  String _getColdDisease(String cropId) {
    switch (cropId) {
      case 'rice': return 'cold injury';
      case 'tomato': return 'chilling injury';
      case 'chilli': return 'cold damage';
      case 'maize': return 'chilling injury';
      case 'orange': return 'frost damage';
      case 'pomegranate': return 'cold-induced fruit drop';
      default: return 'cold-related diseases';
    }
  }

  ({double tempMin, double tempMax, double humidityMin, double humidityMax}) _getOptimalConditions(String cropId) {
    switch (cropId) {
      case 'rice':
        return (tempMin: 20, tempMax: 35, humidityMin: 60, humidityMax: 80);
      case 'wheat':
        return (tempMin: 10, tempMax: 25, humidityMin: 40, humidityMax: 60);
      case 'cotton':
        return (tempMin: 25, tempMax: 35, humidityMin: 40, humidityMax: 60);
      case 'tomato':
        return (tempMin: 18, tempMax: 29, humidityMin: 50, humidityMax: 70);
      case 'potato':
        return (tempMin: 15, tempMax: 22, humidityMin: 60, humidityMax: 80);
      case 'chilli':
        return (tempMin: 20, tempMax: 30, humidityMin: 50, humidityMax: 70);
      case 'sugarcane':
        return (tempMin: 20, tempMax: 38, humidityMin: 60, humidityMax: 80);
      case 'maize':
        return (tempMin: 18, tempMax: 32, humidityMin: 50, humidityMax: 75);
      case 'orange':
        return (tempMin: 15, tempMax: 30, humidityMin: 50, humidityMax: 70);
      case 'pomegranate':
        return (tempMin: 18, tempMax: 35, humidityMin: 40, humidityMax: 60);
      default:
        return (tempMin: 20, tempMax: 30, humidityMin: 50, humidityMax: 70);
    }
  }

  String _getCropRiskDescription(String cropId, WeatherData weather) {
    final temp = weather.temperature;
    final humidity = weather.humidity;

    if (humidity > 80) {
      return 'High humidity at ${humidity.toStringAsFixed(0)}% creates ideal conditions for disease in ${CropTypes.supportedCrops.firstWhere((c) => c.id == cropId).name}';
    }
    if (temp > 35) {
      return 'Extreme heat (${temp.toStringAsFixed(0)}°C) may stress plants and reduce yields';
    }
    if (temp < 10) {
      return 'Cold temperatures (${temp.toStringAsFixed(0)}°C) may slow growth and increase disease susceptibility';
    }
    return 'Weather conditions are within acceptable range for this crop';
  }

  String _getBestAction(String cropId, String riskLevel, WeatherData weather) {
    if (riskLevel == 'high') {
      if (weather.humidity > 80) return 'Apply preventive fungicide spray';
      if (weather.temperature > 35) return 'Increase irrigation frequency';
      return 'Inspect fields immediately for symptoms';
    }
    if (riskLevel == 'medium') {
      return 'Monitor crop closely over next 24 hours';
    }
    return 'Continue regular farming activities';
  }

  String _calculateOverallRisk(List<CropWeatherSuggestion> suggestions) {
    final highCount = suggestions.where((s) => s.riskLevel == 'high').length;
    final medCount = suggestions.where((s) => s.riskLevel == 'medium').length;

    if (highCount >= 3) return 'high';
    if (highCount >= 1 || medCount >= 4) return 'medium';
    return 'low';
  }

  String _generateSummary(WeatherData weather) {
    final parts = <String>[];
    parts.add('${(weather.temperature ?? 0).toStringAsFixed(0)}°C');
    parts.add('${(weather.humidity ?? 0).toStringAsFixed(0)}% humidity');
    if ((weather.rainfall ?? 0) > 0) {
      parts.add('${weather.rainfall!.toStringAsFixed(1)}mm rain');
    }
    parts.add(weather.description.toLowerCase());
    return parts.join(', ');
  }

  List<String> _generateAlerts(WeatherData weather) {
    final alerts = <String>[];
    if ((weather.humidity ?? 0) > 85) {
      alerts.add('Very high humidity - fungal outbreak likely');
    }
    if ((weather.temperature ?? 0) > 38) {
      alerts.add('Heat wave warning - protect livestock and crops');
    }
    if ((weather.rainfall ?? 0) > 15) {
      alerts.add('Heavy rainfall expected - secure loose soil');
    }
    if ((weather.windSpeed ?? 0) > 30) {
      alerts.add('Strong winds - support tall crops');
    }
    return alerts;
  }

  String _getSeasonalTip(WeatherData weather) {
    final month = DateTime.now().month;
    if (month >= 6 && month <= 9) {
      return 'Monsoon season: Focus on drainage and fungal disease prevention';
    } else if (month >= 10 && month <= 11) {
      return 'Post-monsoon: Good time for Rabi crop sowing';
    } else if (month >= 12 && month <= 2) {
      return 'Winter season: Protect sensitive crops from cold waves';
    } else if (month >= 3 && month <= 5) {
      return 'Summer: Ensure adequate irrigation and mulching';
    }
    return 'Monitor weather daily and plan activities accordingly';
  }
}

final weatherAdvisoryServiceProvider = Provider<WeatherAdvisoryService>((ref) {
  final weatherService = ref.watch(weatherServiceProvider);
  return WeatherAdvisoryService(weatherService: weatherService);
});
