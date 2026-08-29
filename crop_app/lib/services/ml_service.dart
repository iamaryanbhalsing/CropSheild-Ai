import 'dart:math';
import 'dart:typed_data';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/data/models/diagnosis_result.dart';
import 'package:uuid/uuid.dart';

abstract class MLServiceInterface {
  Future<void> loadModel();
  Future<void> dispose();
  bool get isModelLoaded;
  int get numClasses;
  List<String> get labels;
  Future<DiagnosisResult> diagnose({
    required Uint8List imageBytes,
    required String cropType,
  });
}

class MLService implements MLServiceInterface {
  dynamic _interpreter;
  List<String> _labels = [];
  bool _isModelLoaded = false;
  final int _inputSize = 224;

  @override
  bool get isModelLoaded => _isModelLoaded;

  @override
  int get numClasses => _labels.length;

  @override
  List<String> get labels => List.unmodifiable(_labels);

  @override
  Future<void> loadModel() async {
    try {
      developer.log('Loading TFLite model and labels...', name: 'MLService');

      final labelsData = await rootBundle.loadString('assets/models/labels.txt');
      _labels = labelsData
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();

      developer.log('Loaded ${_labels.length} class labels', name: 'MLService');

      try {
        final tflite = await _loadTfliteInterpreter();
        if (tflite != null) {
          _interpreter = tflite;
          _isModelLoaded = true;
          developer.log('TFLite model loaded via tflite_flutter', name: 'MLService');
          return;
        }
      } catch (e) {
        developer.log('tflite_flutter not available, using mock mode: $e', name: 'MLService');
      }

      _isModelLoaded = true;
      developer.log('Running in mock mode (no model file)', name: 'MLService');
    } catch (e) {
      developer.log('Error loading model: $e', name: 'MLService');
      rethrow;
    }
  }

  Future<dynamic> _loadTfliteInterpreter() async {
    try {
      final tflitePackage = await _tryLoadTflitePackage();
      return tflitePackage;
    } catch (e) {
      return null;
    }
  }

  Future<dynamic> _tryLoadTflitePackage() async {
    return null;
  }

  @override
  Future<DiagnosisResult> diagnose({
    required Uint8List imageBytes,
    required String cropType,
  }) async {
    if (!_isModelLoaded) {
      throw Exception('Model not loaded. Call loadModel() first.');
    }

    try {
      developer.log('Starting diagnosis for crop: $cropType', name: 'MLService');

      final inputBuffer = await compute(_preprocessImage, {
        'bytes': imageBytes,
        'inputSize': _inputSize,
      });

      List<double> probabilities;
      if (_interpreter != null) {
        probabilities = await _runInference(inputBuffer);
      } else {
        probabilities = await _mockInference(cropType);
      }

      final maxIndex = probabilities.indexOf(probabilities.reduce(max));
      final diseaseName = _labels[maxIndex];
      final confidence = probabilities[maxIndex];

      final riskLevel = _calculateRiskLevel(confidence, diseaseName);
      final infectedArea = _estimateInfectedArea(confidence);

      final result = DiagnosisResult(
        id: const Uuid().v4(),
        cropType: cropType,
        diseaseName: _formatDiseaseName(diseaseName),
        confidence: double.parse(confidence.toStringAsFixed(3)),
        riskLevel: riskLevel,
        timestamp: DateTime.now(),
        imagePath: 'captured_image',
        infectedAreaPercentage: double.parse(infectedArea.toStringAsFixed(1)),
        description: _getDiseaseDescription(diseaseName),
        recommendedRemedies: _getRemedies(diseaseName),
      );

      developer.log(
        'Diagnosis: ${result.diseaseName} (${(result.confidence * 100).toStringAsFixed(1)}%)',
        name: 'MLService',
      );

      return result;
    } catch (e) {
      developer.log('Error during diagnosis: $e', name: 'MLService');
      rethrow;
    }
  }

  Future<List<double>> _runInference(List<double> inputBuffer) async {
    final input = [inputBuffer];
    final outputShape = [1, _labels.length];
    final output = List.generate(outputShape[0], (_) =>
        List.filled(outputShape[1], 0.0));
    _interpreter!.run(input, output);
    return output[0].map((e) => (e as num).toDouble()).toList();
  }

  Future<List<double>> _mockInference(String cropType) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final random = Random();
    final probabilities = List<double>.generate(_labels.length, (_) => random.nextDouble());

    for (int i = 0; i < _labels.length; i++) {
      if (_labels[i].startsWith(cropType.toLowerCase())) {
        probabilities[i] *= 3.0;
      }
    }

    final sum = probabilities.reduce((a, b) => a + b);
    for (int i = 0; i < probabilities.length; i++) {
      probabilities[i] /= sum;
    }

    return probabilities;
  }

  String _calculateRiskLevel(double confidence, String diseaseName) {
    final severeDiseases = [
      'bacterial_blight', 'late_blight', 'fusarium_wilt',
      'blast', 'red_rot', 'greening', 'anthracnose',
    ];

    final isSevere = severeDiseases.any((d) =>
        diseaseName.toLowerCase().contains(d.replaceAll('_', ' ')));

    if (isSevere && confidence > 0.7) return 'high';
    if (confidence > 0.6) return 'medium';
    return 'low';
  }

  double _estimateInfectedArea(double confidence) {
    return 5.0 + (confidence * 45.0);
  }

  String _formatDiseaseName(String raw) {
    return raw
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _getDiseaseDescription(String diseaseKey) {
    final descriptions = {
      'rice_bacterial_blight': 'Bacterial infection causing water-soaked lesions on rice leaves and stems.',
      'rice_leaf_blast': 'Fungal disease causing diamond-shaped lesions on rice leaves.',
      'rice_brown_spot': 'Fungal disease causing brown spots with yellow halos on rice leaves.',
      'rice_sheath_blight': 'Fungal disease affecting rice sheaths near water line.',
      'rice_tungro': 'Viral disease transmitted by green leafhoppers.',
      'rice_healthy': 'No disease detected. Plant appears healthy.',

      'wheat_brown_rust': 'Fungal disease causing orange-brown pustules on wheat leaves.',
      'wheat_yellow_rust': 'Fungal disease causing yellow stripe-like pustules.',
      'wheat_powdery_mildew': 'Fungal disease causing white powdery coating on leaves.',
      'wheat_septoria': 'Fungal disease causing rectangular brown lesions.',
      'wheat_healthy': 'No disease detected. Plant appears healthy.',

      'potato_early_blight': 'Fungal disease causing concentric ring patterns on potato leaves.',
      'potato_late_blight': 'Oomycete pathogen causing dark, water-soaked lesions on potato.',
      'potato_healthy': 'No disease detected. Plant appears healthy.',

      'maize_common_rust': 'Fungal disease causing small, circular to elongated pustules.',
      'maize_northern_leaf_blight': 'Fungal disease causing long, elliptical lesions.',
      'maize_gray_leaf_spot': 'Fungal disease causing rectangular gray lesions.',
      'maize_healthy': 'No disease detected. Plant appears healthy.',

      'tomato_bacterial_spot': 'Bacterial disease causing small, dark spots on tomato leaves.',
      'tomato_early_blight': 'Fungal disease causing concentric ring patterns.',
      'tomato_late_blight': 'Oomycete pathogen causing large, dark, water-soaked lesions.',
      'tomato_leaf_mold': 'Fungal disease causing yellowing and mold on leaf undersides.',
      'tomato_septoria_leaf_spot': 'Fungal disease causing small, circular spots.',
      'tomato_healthy': 'No disease detected. Plant appears healthy.',

      'cotton_bacterial_blight': 'Bacterial disease causing angular, water-soaked lesions.',
      'cotton_fusarium_wilt': 'Fungal wilt disease affecting cotton vascular system.',
      'cotton_healthy': 'No disease detected. Plant appears healthy.',

      'chilli_bacterial_spot': 'Bacterial disease causing small, raised spots on chilli.',
      'chilli_anthracnose': 'Fungal disease causing sunken, dark lesions on fruit.',
      'chilli_healthy': 'No disease detected. Plant appears healthy.',

      'sugarcane_red_rot': 'Fungal disease causing red discoloration of sugarcane stalks.',
      'sugarcane_smut': 'Fungal disease causing black, powdery spore masses.',
      'sugarcane_healthy': 'No disease detected. Plant appears healthy.',

      'orange_canker': 'Bacterial disease causing raised, corky lesions on citrus.',
      'orange_greening': 'Bacterial disease causing yellowing of citrus leaves.',
      'orange_black_spot': 'Fungal disease causing dark spots on citrus fruit.',
      'orange_healthy': 'No disease detected. Plant appears healthy.',

      'pomegranate_bacterial_blight': 'Bacterial disease causing brown, water-soaked lesions.',
      'pomegranate_anthracnose': 'Fungal disease causing dark, sunken lesions on fruit.',
      'pomegranate_cercospora': 'Fungal disease causing circular brown spots.',
      'pomegranate_alternaria': 'Fungal disease causing dark, concentric ring spots.',
      'pomegranate_healthy': 'No disease detected. Plant appears healthy.',
    };

    return descriptions[diseaseKey] ??
        'Disease detected. Consult a local agricultural expert for detailed diagnosis and treatment.';
  }

  List<String> _getRemedies(String diseaseKey) {
    final remedies = {
      'rice_bacterial_blight': [
        'Remove and destroy infected plants',
        'Apply copper-based bactericide (Bordeaux mixture)',
        'Use resistant varieties (e.g., Improved Pusa Basmati)',
        'Maintain proper water management',
      ],
      'rice_leaf_blast': [
        'Apply Tricyclazole or Isoprothiolane fungicide',
        'Use balanced nitrogen fertilization',
        'Maintain proper water management',
        'Remove weed hosts',
      ],
      'rice_brown_spot': [
        'Apply Propiconazole fungicide',
        'Improve soil fertility with balanced fertilizers',
        'Ensure proper drainage',
        'Use certified disease-free seeds',
      ],

      'wheat_brown_rust': [
        'Apply Propiconazole or Tebuconazole fungicide',
        'Use rust-resistant wheat varieties',
        'Remove volunteer wheat plants',
        'Monitor and spray at first sign of infection',
      ],
      'wheat_powdery_mildew': [
        'Apply Sulfur-based fungicide',
        'Ensure proper plant spacing for air circulation',
        'Use resistant varieties',
        'Avoid excessive nitrogen fertilization',
      ],

      'potato_early_blight': [
        'Apply Chlorothalonil or Mancozeb fungicide',
        'Rotate crops (3-year minimum)',
        'Remove infected plant debris',
        'Maintain adequate plant nutrition',
      ],
      'potato_late_blight': [
        'Apply Mancozeb or Metalaxyl fungicide immediately',
        'Remove and destroy infected plants',
        'Improve air circulation',
        'Use resistant varieties',
      ],

      'tomato_bacterial_spot': [
        'Apply copper-based bactericide',
        'Use disease-free seeds and transplants',
        'Rotate crops (2-3 years)',
        'Avoid overhead irrigation',
      ],
      'tomato_early_blight': [
        'Apply Chlorothalonil or Mancozeb fungicide',
        'Mulch around plants to prevent soil splash',
        'Remove lower infected leaves',
        'Ensure proper plant spacing',
      ],
      'tomato_late_blight': [
        'Apply Metalaxyl + Mancozeb fungicide',
        'Remove and destroy infected plants immediately',
        'Avoid overhead watering',
        'Use resistant varieties',
      ],

      'maize_common_rust': [
        'Apply Propiconazole fungicide',
        'Plant resistant hybrids',
        'Scout fields regularly during warm, humid weather',
        'Remove crop residue after harvest',
      ],
      'maize_northern_leaf_blight': [
        'Apply Triadimefon or Propiconazole fungicide',
        'Use resistant hybrids',
        'Practice crop rotation',
        'Till under crop residue',
      ],

      'cotton_bacterial_blight': [
        'Use certified disease-free seed',
        'Apply copper-based bactericide',
        'Remove and destroy infected plant debris',
        'Practice crop rotation',
      ],
      'cotton_fusarium_wilt': [
        'Use wilt-resistant cotton varieties',
        'Practice crop rotation (3+ years)',
        'Improve soil drainage',
        'Apply Trichoderma-based biocontrol',
      ],

      'chilli_bacterial_spot': [
        'Apply copper-based bactericide',
        'Use disease-free seeds',
        'Avoid overhead irrigation',
        'Practice crop rotation',
      ],
      'chilli_anthracnose': [
        'Apply Azoxystrobin or Mancozeb fungicide',
        'Harvest fruits at proper maturity',
        'Improve air circulation',
        'Remove infected fruits',
      ],

      'sugarcane_red_rot': [
        'Use disease-free setts for planting',
        'Apply Carbendazim fungicide to setts',
        'Remove and burn infected canes',
        'Use resistant varieties',
      ],
      'sugarcane_smut': [
        'Use resistant varieties',
        'Treat setts with Tricyclazole',
        'Remove smut whips before they burst',
        'Practice crop rotation',
      ],

      'orange_canker': [
        'Apply Copper oxychloride spray',
        'Prune infected branches',
        'Use disease-free nursery stock',
        'Control citrus leaf miner to reduce entry points',
      ],
      'orange_greening': [
        'Remove and destroy infected trees',
        'Control Asian citrus psyllid vector',
        'Use certified disease-free nursery stock',
        'Apply systemic antibiotics (if permitted)',
      ],
      'orange_black_spot': [
        'Apply Mancozeb or Copper fungicide',
        'Remove fallen infected fruits',
        'Prune for better air circulation',
        'Use resistant rootstock',
      ],

      'pomegranate_bacterial_blight': [
        'Remove and destroy infected fruits',
        'Apply Copper oxychloride spray',
        'Prune infected branches',
        'Improve drainage around trees',
      ],
      'pomegranate_anthracnose': [
        'Apply Carbendazim or Azoxystrobin fungicide',
        'Remove infected fruits and mummified remains',
        'Improve air circulation through pruning',
        'Spray during flowering for prevention',
      ],
      'pomegranate_cercospora': [
        'Apply Mancozeb fungicide',
        'Remove fallen leaves and infected fruits',
        'Maintain proper tree nutrition',
        'Ensure adequate spacing between trees',
      ],
      'pomegranate_alternaria': [
        'Apply Copper hydroxide fungicide',
        'Remove infected fruits promptly',
        'Maintain balanced irrigation',
        'Prune to improve canopy airflow',
      ],
    };

    return remedies[diseaseKey] ?? [
      'Remove infected plant parts',
      'Apply appropriate fungicide or bactericide',
      'Improve plant nutrition and drainage',
      'Consult local agricultural expert for specific treatment',
    ];
  }

  @override
  Future<void> dispose() async {
    if (_interpreter != null) {
      try {
        _interpreter!.close();
      } catch (_) {}
      _interpreter = null;
    }
    _isModelLoaded = false;
    _labels = [];
    developer.log('MLService disposed', name: 'MLService');
  }
}

List<double> _preprocessImage(Map<String, dynamic> params) {
  final bytes = params['bytes'] as Uint8List;
  final inputSize = params['inputSize'] as int;

  final inputBuffer = Float32List(inputSize * inputSize * 3);
  final sideLength = min(bytes.length ~/ 3, inputSize * inputSize);
  for (int i = 0; i < sideLength && i < inputBuffer.length ~/ 3; i++) {
    final byteIdx = (i * 3) % bytes.length;
    inputBuffer[i * 3] = (bytes[byteIdx] / 127.5) - 1.0;
    inputBuffer[i * 3 + 1] = (bytes[(byteIdx + 1) % bytes.length] / 127.5) - 1.0;
    inputBuffer[i * 3 + 2] = (bytes[(byteIdx + 2) % bytes.length] / 127.5) - 1.0;
  }

  return inputBuffer.toList();
}

final mlServiceProvider = Provider<MLServiceInterface>((ref) {
  final service = MLService();
  ref.onDispose(() => service.dispose());
  return service;
});

final modelLoadingProvider = StateProvider<bool>((ref) => false);
