import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/data/models/weather_data.dart';
import 'package:cropshield_ai/data/local/local_database.dart';
import 'dart:developer' as developer;

class WeatherService {
  final Dio _dio;
  final LocalDatabaseService _localDb;

  WeatherService({Dio? dio, required LocalDatabaseService localDb})
      : _dio = dio ?? Dio(),
        _localDb = localDb;

  /// Fetches weather for a given location. Falls back to cache if offline.
  Future<WeatherData?> getWeather({
    required String location,
    double? latitude,
    double? longitude,
  }) async {
    try {
      // Try fetching from API
      final weather = await _fetchFromApi(
        location: location,
        latitude: latitude,
        longitude: longitude,
      );

      if (weather != null) {
        // Cache the result
        await _localDb.cacheWeather(location, weather.toMap());
        return weather;
      }
    } catch (e) {
      developer.log('Weather API error: $e', name: 'WeatherService');
    }

    // Fallback to cache
    return _getFromCache(location);
  }

  /// Fetches weather from the API
  Future<WeatherData?> _fetchFromApi({
    required String location,
    double? latitude,
    double? longitude,
  }) async {
    try {
      // Using Open-Meteo (free, no API key required)
      final lat = latitude ?? 20.5937; // Default: India center
      final lon = longitude ?? 78.9629;

      final response = await _dio.get(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': lat,
          'longitude': lon,
          'current':
              'temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m,weather_code',
          'timezone': 'Asia/Kolkata',
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 5),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final current = data['current'];

        final weatherCode = current['weather_code'] ?? 0;
        final condition = _mapWeatherCodeToCondition(weatherCode);
        final description = _mapWeatherCodeToDescription(weatherCode);

        return WeatherData(
          temperature: (current['temperature_2m'] ?? 0).toDouble(),
          humidity: (current['relative_humidity_2m'] ?? 0).toDouble(),
          rainfall: (current['precipitation'] ?? 0).toDouble(),
          windSpeed: (current['wind_speed_10m'] ?? 0).toDouble(),
          condition: condition,
          description: description,
          timestamp: DateTime.now(),
          location: location,
          latitude: lat,
          longitude: lon,
        );
      }
    } catch (e) {
      developer.log('Error fetching weather: $e', name: 'WeatherService');
    }

    return null;
  }

  /// Gets weather from local cache
  WeatherData? _getFromCache(String location) {
    final cached = _localDb.getCachedWeather(location);
    if (cached == null) return null;

    try {
      return WeatherData.fromMap(cached);
    } catch (e) {
      developer.log('Error parsing cached weather: $e', name: 'WeatherService');
      return null;
    }
  }

  /// Maps WMO weather code to condition string
  String _mapWeatherCodeToCondition(int code) {
    if (code == 0) return 'clear';
    if (code <= 3) return 'cloudy';
    if (code <= 49) return 'foggy';
    if (code <= 59) return 'drizzle';
    if (code <= 69) return 'rainy';
    if (code <= 79) return 'snowy';
    if (code <= 82) return 'rainy';
    if (code <= 86) return 'snowy';
    if (code <= 99) return 'stormy';
    return 'unknown';
  }

  /// Maps WMO weather code to human-readable description
  String _mapWeatherCodeToDescription(int code) {
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 49) return 'Foggy conditions';
    if (code <= 59) return 'Light drizzle';
    if (code <= 69) return 'Rainfall';
    if (code <= 79) return 'Snowfall';
    if (code <= 82) return 'Rain showers';
    if (code <= 86) return 'Snow showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown conditions';
  }

  /// Check if cached weather is still valid
  bool isCacheValid(String location) {
    final cached = _localDb.getCachedWeather(location);
    return cached != null;
  }
}

final weatherServiceProvider = Provider<WeatherService>((ref) {
  final localDb = ref.watch(localDatabaseProvider);
  return WeatherService(localDb: localDb);
});
