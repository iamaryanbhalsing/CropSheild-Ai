import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/data/models/diagnosis_result.dart';
import 'package:cropshield_ai/services/ml_service.dart';
import 'package:cropshield_ai/services/tts_service.dart';
import 'package:cropshield_ai/services/weather_service.dart';
import 'package:cropshield_ai/services/risk_prediction_service.dart';
import 'package:cropshield_ai/data/local/local_database.dart';
import 'package:cropshield_ai/features/voice/presentation/voice_guidance_widget.dart';
import 'package:cropshield_ai/features/weather/presentation/weather_widget.dart';
import 'package:cropshield_ai/features/weather/presentation/risk_badge.dart';
import 'package:go_router/go_router.dart';

class DiagnosisResultScreen extends ConsumerStatefulWidget {
  final Uint8List? imageBytes;
  final String cropType;

  const DiagnosisResultScreen({
    super.key,
    this.imageBytes,
    required this.cropType,
  });

  @override
  ConsumerState<DiagnosisResultScreen> createState() =>
      _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends ConsumerState<DiagnosisResultScreen> {
  DiagnosisResult? _result;
  RiskPrediction? _riskPrediction;
  bool _isLoading = true;
  bool _isLoadingWeather = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _runDiagnosis();
  }

  Future<void> _runDiagnosis() async {
    try {
      final mlService = ref.read(mlServiceProvider);

      if (widget.imageBytes == null || widget.imageBytes!.isEmpty) {
        setState(() {
          _error = 'No image data received';
          _isLoading = false;
        });
        return;
      }

      final result = await mlService.diagnose(
        imageBytes: widget.imageBytes!,
        cropType: widget.cropType,
      );

      final localDb = ref.read(localDatabaseProvider);
      await localDb.saveScanRecord({
        'cropType': result.cropType,
        'diseaseName': result.diseaseName,
        'confidence': result.confidence,
        'riskLevel': result.riskLevel,
        'imagePath': result.imagePath,
        'infectedAreaPercentage': result.infectedAreaPercentage,
      });

      if (mounted) {
        setState(() {
          _result = result;
          _isLoading = false;
        });

        _speakResult(result);
        _fetchWeatherAndPredictRisk(result);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchWeatherAndPredictRisk(DiagnosisResult result) async {
    setState(() => _isLoadingWeather = true);

    try {
      final weatherService = ref.read(weatherServiceProvider);
      final riskService = ref.read(riskPredictionServiceProvider);

      final weather = await weatherService.getWeather(
        location: 'current',
      );

      final prediction = riskService.predict(
        diagnosisResult: result,
        weatherData: weather,
      );

      if (mounted) {
        setState(() {
          _riskPrediction = prediction;
          _isLoadingWeather = false;
        });
      }
    } catch (e) {
      final riskService = ref.read(riskPredictionServiceProvider);
      final prediction = riskService.predict(
        diagnosisResult: result,
      );

      if (mounted) {
        setState(() {
          _riskPrediction = prediction;
          _isLoadingWeather = false;
        });
      }
    }
  }

  Future<void> _speakResult(DiagnosisResult result) async {
    final tts = ref.read(ttsServiceProvider);
    String text = 'Disease detected: ${result.diseaseName}. '
        'Confidence: ${(result.confidence * 100).toStringAsFixed(1)} percent. ';

    if (_riskPrediction != null) {
      text += 'Risk level: ${_riskPrediction!.overallRisk}. ';
    } else {
      text += 'Risk level: ${result.riskLevel}. ';
    }

    text += 'Tap View Treatment Advisory for recommended remedies.';
    await tts.speak(text);
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'high':
        return AppColors.riskHigh;
      case 'medium':
        return AppColors.riskMedium;
      case 'low':
        return AppColors.riskLow;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getRiskIcon(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'high':
        return Icons.warning_amber;
      case 'medium':
        return Icons.info_outline;
      case 'low':
        return Icons.check_circle_outline;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnosis Result'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        actions: [
          if (_result != null)
            IconButton(
              icon: const Icon(Icons.volume_up),
              onPressed: () => _speakResult(_result!),
              tooltip: 'Play voice guidance',
            ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingState()
          : _error != null
              ? _buildErrorState()
              : _buildResultState(),
      bottomNavigationBar: _isLoading || _error != null || _result == null
          ? null
          : _buildBottomBar(),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: AppSpacing.md),
          Text('Analyzing image...', style: AppTypography.bodyLarge),
          SizedBox(height: AppSpacing.sm),
          Text('Running on-device AI model', style: AppTypography.bodySmall),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: AppSpacing.md),
            const Text('Diagnosis Failed', style: AppTypography.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error ?? 'Unknown error occurred',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _runDiagnosis();
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultState() {
    if (_result == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image Preview
          ClipRRect(
            borderRadius: AppRadius.radiusLg,
            child: widget.imageBytes != null
                ? Image.memory(
                    widget.imageBytes!,
                    height: 200,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 200,
                    color: AppColors.muted,
                    child: const Icon(Icons.image, size: 64, color: AppColors.textSecondary),
                  ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Voice Guidance Bar
          VoiceGuidanceBar(
            text: 'Disease detected: ${_result!.diseaseName}. '
                'Confidence: ${(_result!.confidence * 100).toStringAsFixed(1)} percent.',
            label: 'Hear diagnosis result',
          ),
          const SizedBox(height: AppSpacing.md),

          // Disease Name & Confidence
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _result!.diseaseName,
                          style: AppTypography.headlineMedium,
                        ),
                      ),
                      VoiceGuidanceButton(
                        text: _result!.diseaseName,
                        size: 36,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Crop: ${_result!.cropType.toUpperCase()}',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      const Text('Confidence: '),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: _result!.confidence,
                          backgroundColor: AppColors.muted,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getRiskColor(_result!.riskLevel),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${(_result!.confidence * 100).toStringAsFixed(1)}%',
                        style: AppTypography.labelLarge,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Low Confidence Warning
          if (_result!.confidence < 0.6) ...[
            const SizedBox(height: AppSpacing.md),
            Card(
              color: AppColors.warning.withOpacity(0.1),
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.warning),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Low confidence result. Please retake the photo or consult a local expert.',
                        style: AppTypography.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Weather Widget
          const SizedBox(height: AppSpacing.md),
          WeatherWidget(
            isLoading: _isLoadingWeather,
          ),

          // Risk Prediction Badge (weather-enhanced)
          if (_riskPrediction != null) ...[
            const SizedBox(height: AppSpacing.md),
            RiskBadge(prediction: _riskPrediction!),
          ],

          // Infected Area
          if (_result!.infectedAreaPercentage != null) ...[
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Infected Area',
                            style: AppTypography.titleMedium,
                          ),
                        ),
                        VoiceGuidanceButton(
                          text: 'Infected area: ${_result!.infectedAreaPercentage!.toStringAsFixed(1)} percent of leaf surface',
                          size: 36,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Icon(
                          Icons.water_drop_outlined,
                          color: _getRiskColor(_result!.riskLevel),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '${_result!.infectedAreaPercentage!.toStringAsFixed(1)}% of leaf surface',
                          style: AppTypography.bodyLarge,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Description
          if (_result!.description != null) ...[
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'About This Disease',
                            style: AppTypography.titleMedium,
                          ),
                        ),
                        VoiceGuidanceButton(
                          text: _result!.description!,
                          size: 36,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _result!.description!,
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],

          // View Advisory Button
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                context.push('/diagnosis/advisory', extra: _result);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              icon: const Icon(Icons.medication),
              label: const Text(
                'View Treatment Advisory',
                style: AppTypography.labelLarge,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.camera_alt),
                label: const Text('New Scan'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: Share result
                },
                icon: const Icon(Icons.share),
                label: const Text('Share'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
