import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/services/risk_prediction_service.dart';
import 'package:cropshield_ai/data/models/diagnosis_result.dart';
import 'package:cropshield_ai/data/models/weather_data.dart';

void main() {
  late RiskPredictionService riskService;

  setUp(() {
    riskService = RiskPredictionService();
  });

  group('RiskPredictionService', () {
    DiagnosisResult createDiagnosis({
      String diseaseName = 'Late Blight',
      double confidence = 0.85,
      double infectedArea = 25.0,
    }) {
      return DiagnosisResult(
        id: 'test-id',
        cropType: 'tomato',
        diseaseName: diseaseName,
        confidence: confidence,
        riskLevel: 'medium',
        timestamp: DateTime.now(),
        infectedAreaPercentage: infectedArea,
      );
    }

    WeatherData createWeather({
      double temperature = 28.0,
      double humidity = 75.0,
      double? rainfall = 10.0,
    }) {
      return WeatherData(
        temperature: temperature,
        humidity: humidity,
        rainfall: rainfall,
        condition: 'rainy',
        description: 'Light rain',
        timestamp: DateTime.now(),
        location: 'test',
      );
    }

    test('should predict risk without weather data (vision-only)', () {
      final diagnosis = createDiagnosis();
      final prediction = riskService.predict(diagnosisResult: diagnosis);

      expect(prediction.overallRisk, isNotEmpty);
      expect(prediction.riskScore, greaterThanOrEqualTo(0.0));
      expect(prediction.riskScore, lessThanOrEqualTo(1.0));
      expect(prediction.isWeatherBased, isFalse);
      expect(prediction.explanation, isNotEmpty);
      expect(prediction.riskFactors, isNotEmpty);
      expect(prediction.recommendations, isNotEmpty);
    });

    test('should predict risk with weather data', () {
      final diagnosis = createDiagnosis();
      final weather = createWeather();
      final prediction = riskService.predict(
        diagnosisResult: diagnosis,
        weatherData: weather,
      );

      expect(prediction.overallRisk, isNotEmpty);
      expect(prediction.riskScore, greaterThanOrEqualTo(0.0));
      expect(prediction.riskScore, lessThanOrEqualTo(1.0));
      expect(prediction.isWeatherBased, isTrue);
      expect(prediction.weather, isNotNull);
    });

    test('high humidity increases risk for fungal diseases', () {
      final diagnosis = createDiagnosis(diseaseName: 'Blast');
      
      final lowHumidityPrediction = riskService.predict(
        diagnosisResult: diagnosis,
        weatherData: createWeather(humidity: 30.0),
      );
      
      final highHumidityPrediction = riskService.predict(
        diagnosisResult: diagnosis,
        weatherData: createWeather(humidity: 85.0),
      );

      expect(
        highHumidityPrediction.riskScore,
        greaterThan(lowHumidityPrediction.riskScore),
      );
    });

    test('rainfall increases risk', () {
      final diagnosis = createDiagnosis(diseaseName: 'Late Blight');
      
      final noRainPrediction = riskService.predict(
        diagnosisResult: diagnosis,
        weatherData: createWeather(rainfall: 0),
      );
      
      final heavyRainPrediction = riskService.predict(
        diagnosisResult: diagnosis,
        weatherData: createWeather(rainfall: 20.0),
      );

      expect(
        heavyRainPrediction.riskScore,
        greaterThan(noRainPrediction.riskScore),
      );
    });

    test('high confidence increases base risk', () {
      final lowConfidence = createDiagnosis(confidence: 0.5);
      final highConfidence = createDiagnosis(confidence: 0.95);
      
      final lowPrediction = riskService.predict(diagnosisResult: lowConfidence);
      final highPrediction = riskService.predict(diagnosisResult: highConfidence);

      expect(
        highPrediction.riskScore,
        greaterThan(lowPrediction.riskScore),
      );
    });

    test('large infected area increases risk', () {
      final smallArea = createDiagnosis(infectedArea: 5.0);
      final largeArea = createDiagnosis(infectedArea: 40.0);
      
      final smallPrediction = riskService.predict(diagnosisResult: smallArea);
      final largePrediction = riskService.predict(diagnosisResult: largeArea);

      expect(
        largePrediction.riskScore,
        greaterThan(smallPrediction.riskScore),
      );
    });

    test('severe diseases have higher baseline risk', () {
      final mildDisease = createDiagnosis(diseaseName: 'Powdery Mildew');
      final severeDisease = createDiagnosis(diseaseName: 'Bacterial Blight');
      
      final mildPrediction = riskService.predict(diagnosisResult: mildDisease);
      final severePrediction = riskService.predict(diagnosisResult: severeDisease);

      expect(
        severePrediction.riskScore,
        greaterThanOrEqualTo(mildPrediction.riskScore),
      );
    });

    test('risk level is correctly categorized', () {
      // High risk scenario
      final highRiskDiagnosis = createDiagnosis(
        diseaseName: 'Bacterial Blight',
        confidence: 0.95,
        infectedArea: 40.0,
      );
      final highRiskWeather = createWeather(
        temperature: 30.0,
        humidity: 85.0,
        rainfall: 15.0,
      );
      
      final highPrediction = riskService.predict(
        diagnosisResult: highRiskDiagnosis,
        weatherData: highRiskWeather,
      );

      expect(highPrediction.overallRisk, 'high');

      // Low risk scenario
      final lowRiskDiagnosis = createDiagnosis(
        diseaseName: 'Healthy',
        confidence: 0.3,
        infectedArea: 2.0,
      );
      final lowRiskWeather = createWeather(
        temperature: 15.0,
        humidity: 35.0,
        rainfall: 0,
      );
      
      final lowPrediction = riskService.predict(
        diagnosisResult: lowRiskDiagnosis,
        weatherData: lowRiskWeather,
      );

      expect(lowPrediction.overallRisk, 'low');
    });

    test('explanation includes weather info when available', () {
      final diagnosis = createDiagnosis();
      final weather = createWeather(humidity: 85.0);
      
      final prediction = riskService.predict(
        diagnosisResult: diagnosis,
        weatherData: weather,
      );

      expect(prediction.explanation.toLowerCase(), contains('humidity'));
    });

    test('recommendations are provided', () {
      final diagnosis = createDiagnosis();
      final prediction = riskService.predict(diagnosisResult: diagnosis);

      expect(prediction.recommendations, isNotEmpty);
      expect(prediction.recommendations.length, greaterThanOrEqualTo(2));
    });
  });
}
