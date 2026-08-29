import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/data/models/weather_data.dart';

void main() {
  group('WeatherData', () {
    test('should create instance with required fields', () {
      final weather = WeatherData(
        temperature: 28.5,
        humidity: 75.0,
        condition: 'cloudy',
        description: 'Partly cloudy',
        timestamp: DateTime(2024, 1, 15),
        location: 'Mumbai',
      );

      expect(weather.temperature, 28.5);
      expect(weather.humidity, 75.0);
      expect(weather.condition, 'cloudy');
      expect(weather.description, 'Partly cloudy');
      expect(weather.location, 'Mumbai');
      expect(weather.rainfall, isNull);
      expect(weather.windSpeed, isNull);
    });

    test('should create instance with all fields', () {
      final weather = WeatherData(
        temperature: 32.0,
        humidity: 80.0,
        rainfall: 15.5,
        windSpeed: 25.0,
        condition: 'rainy',
        description: 'Rainfall',
        timestamp: DateTime(2024, 1, 15),
        location: 'Delhi',
        latitude: 28.6139,
        longitude: 77.2090,
      );

      expect(weather.rainfall, 15.5);
      expect(weather.windSpeed, 25.0);
      expect(weather.latitude, 28.6139);
      expect(weather.longitude, 77.2090);
    });

    test('toMap should serialize correctly', () {
      final timestamp = DateTime(2024, 1, 15, 10, 30);
      final weather = WeatherData(
        temperature: 25.0,
        humidity: 65.0,
        condition: 'clear',
        description: 'Clear sky',
        timestamp: timestamp,
        location: 'Pune',
      );

      final map = weather.toMap();

      expect(map['temperature'], 25.0);
      expect(map['humidity'], 65.0);
      expect(map['condition'], 'clear');
      expect(map['location'], 'Pune');
      expect(map['timestamp'], timestamp.toIso8601String());
    });

    test('fromMap should deserialize correctly', () {
      final timestamp = DateTime(2024, 6, 15);
      final map = {
        'temperature': 30.0,
        'humidity': 70.0,
        'rainfall': 5.0,
        'windSpeed': 15.0,
        'condition': 'rainy',
        'description': 'Light rain',
        'timestamp': timestamp.toIso8601String(),
        'location': 'Chennai',
        'latitude': 13.0827,
        'longitude': 80.2707,
      };

      final weather = WeatherData.fromMap(map);

      expect(weather.temperature, 30.0);
      expect(weather.humidity, 70.0);
      expect(weather.rainfall, 5.0);
      expect(weather.windSpeed, 15.0);
      expect(weather.condition, 'rainy');
      expect(weather.location, 'Chennai');
    });

    test('roundtrip toMap/fromMap preserves data', () {
      final original = WeatherData(
        temperature: 28.5,
        humidity: 75.0,
        rainfall: 10.0,
        windSpeed: 20.0,
        condition: 'cloudy',
        description: 'Partly cloudy',
        timestamp: DateTime(2024, 6, 15, 14, 0),
        location: 'Mumbai',
        latitude: 19.0760,
        longitude: 72.8777,
      );

      final restored = WeatherData.fromMap(original.toMap());

      expect(restored.temperature, original.temperature);
      expect(restored.humidity, original.humidity);
      expect(restored.rainfall, original.rainfall);
      expect(restored.windSpeed, original.windSpeed);
      expect(restored.condition, original.condition);
      expect(restored.location, original.location);
    });
  });

  group('Weather risk indicators', () {
    test('isFungalRisk returns true for warm, humid conditions', () {
      final weather = WeatherData(
        temperature: 28.0,
        humidity: 80.0,
        condition: 'cloudy',
        description: '',
        timestamp: DateTime.now(),
        location: 'test',
      );

      expect(weather.isFungalRisk, isTrue);
    });

    test('isFungalRisk returns false for dry conditions', () {
      final weather = WeatherData(
        temperature: 28.0,
        humidity: 40.0,
        condition: 'clear',
        description: '',
        timestamp: DateTime.now(),
        location: 'test',
      );

      expect(weather.isFungalRisk, isFalse);
    });

    test('isBacterialRisk returns true for warm, humid conditions', () {
      final weather = WeatherData(
        temperature: 30.0,
        humidity: 75.0,
        condition: 'cloudy',
        description: '',
        timestamp: DateTime.now(),
        location: 'test',
      );

      expect(weather.isBacterialRisk, isTrue);
    });

    test('isDryStress returns true for hot, dry conditions', () {
      final weather = WeatherData(
        temperature: 38.0,
        humidity: 30.0,
        condition: 'clear',
        description: '',
        timestamp: DateTime.now(),
        location: 'test',
      );

      expect(weather.isDryStress, isTrue);
    });

    test('weatherRiskMultiplier returns high risk for humid, warm weather', () {
      final weather = WeatherData(
        temperature: 30.0,
        humidity: 85.0,
        rainfall: 15.0,
        condition: 'rainy',
        description: '',
        timestamp: DateTime.now(),
        location: 'test',
      );

      expect(weather.weatherRiskMultiplier, greaterThan(0.5));
    });

    test('weatherRiskMultiplier returns low risk for dry, cool weather', () {
      final weather = WeatherData(
        temperature: 15.0,
        humidity: 40.0,
        rainfall: 0,
        condition: 'clear',
        description: '',
        timestamp: DateTime.now(),
        location: 'test',
      );

      expect(weather.weatherRiskMultiplier, lessThan(0.3));
    });
  });
}
