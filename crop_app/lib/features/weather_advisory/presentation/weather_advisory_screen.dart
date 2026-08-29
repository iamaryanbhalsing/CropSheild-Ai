import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/services/weather_advisory_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class WeatherAdvisoryScreen extends ConsumerStatefulWidget {
  const WeatherAdvisoryScreen({super.key});

  @override
  ConsumerState<WeatherAdvisoryScreen> createState() =>
      _WeatherAdvisoryScreenState();
}

class _WeatherAdvisoryScreenState extends ConsumerState<WeatherAdvisoryScreen> {
  RegionWeatherSummary? _summary;
  bool _isLoading = true;
  String? _error;
  bool _hasLocationPermission = false;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    try {
      final status = await Permission.location.request();
      _hasLocationPermission = status.isGranted;

      if (_hasLocationPermission) {
        await _loadAdvisory();
      } else {
        // Load with default location (India center)
        await _loadAdvisoryWithDefaults();
      }
    } catch (e) {
      await _loadAdvisoryWithDefaults();
    }
  }

  Future<void> _loadAdvisory() async {
    setState(() => _isLoading = true);

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final advisoryService = ref.read(weatherAdvisoryServiceProvider);
      final summary = await advisoryService.getRegionalAdvisory(
        latitude: position.latitude,
        longitude: position.longitude,
        regionName: 'Your Region',
      );

      if (mounted) {
        setState(() {
          _summary = summary;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Could not get location. Using default.';
          _isLoading = false;
        });
      }
      await _loadAdvisoryWithDefaults();
    }
  }

  Future<void> _loadAdvisoryWithDefaults() async {
    setState(() => _isLoading = true);

    try {
      final advisoryService = ref.read(weatherAdvisoryServiceProvider);
      final summary = await advisoryService.getRegionalAdvisory(
        latitude: 20.5937, // Default: India center
        longitude: 78.9629,
        regionName: 'Central India',
      );

      if (mounted) {
        setState(() {
          _summary = summary;
          _isLoading = false;
        });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Weather Advisory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _hasLocationPermission ? _loadAdvisory : _requestLocationPermission,
            tooltip: 'Update location',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null && _summary == null
              ? _buildErrorState()
              : _buildContent(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: AppColors.textDisabled),
            const SizedBox(height: AppSpacing.md),
            Text('Could not load weather data', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(_error ?? '', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: _loadAdvisoryWithDefaults,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_summary == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _hasLocationPermission ? _loadAdvisory : _loadAdvisoryWithDefaults,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWeatherHero(),
            const SizedBox(height: AppSpacing.md),
            _buildOverallRiskBanner(),
            const SizedBox(height: AppSpacing.md),
            _buildAlertsSection(),
            const SizedBox(height: AppSpacing.md),
            _buildCropSuggestionsSection(),
            const SizedBox(height: AppSpacing.md),
            _buildSeasonalTip(),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherHero() {
    final weather = _summary!.weather;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.radiusLg,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getWeatherIcon(weather.condition),
                size: 48,
                color: AppColors.onPrimary,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                '${weather.temperature.toStringAsFixed(0)}°C',
                style: AppTypography.displayLarge.copyWith(
                  color: AppColors.onPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            weather.description,
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.onPrimary.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _WeatherStat(
                icon: Icons.water_drop,
                label: 'Humidity',
                value: '${weather.humidity.toStringAsFixed(0)}%',
              ),
              _WeatherStat(
                icon: Icons.air,
                label: 'Wind',
                value: '${(weather.windSpeed ?? 0).toStringAsFixed(0)} km/h',
              ),
              _WeatherStat(
                icon: Icons.umbrella,
                label: 'Rain',
                value: '${(weather.rainfall ?? 0).toStringAsFixed(1)} mm',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverallRiskBanner() {
    final risk = _summary!.overallRisk;
    final color = _getRiskColor(risk);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            risk == 'high' ? Icons.warning_amber : Icons.info_outline,
            color: color,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Overall Risk: ${risk.toUpperCase()}',
                  style: AppTypography.labelLarge.copyWith(color: color),
                ),
                Text(
                  _summary!.summary,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsSection() {
    final alerts = _summary!.generalAlerts;
    if (alerts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.notifications_active, size: 20, color: AppColors.riskHigh),
            const SizedBox(width: AppSpacing.xs),
            Text('Active Alerts', style: AppTypography.labelLarge),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ...alerts.map((alert) => Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: AppSpacing.xs),
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.riskHigh.withOpacity(0.08),
            borderRadius: AppRadius.radiusSm,
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber, size: 16, color: AppColors.riskHigh),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(alert, style: AppTypography.bodySmall),
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildCropSuggestionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.agriculture, size: 20, color: AppColors.primary),
            const SizedBox(width: AppSpacing.xs),
            Text('Crop-Specific Advisory', style: AppTypography.labelLarge),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ..._summary!.cropSuggestions.map((suggestion) =>
          _buildCropSuggestionCard(suggestion),
        ),
      ],
    );
  }

  Widget _buildCropSuggestionCard(CropWeatherSuggestion suggestion) {
    final riskColor = _getRiskColor(suggestion.riskLevel);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSpacing.md, 0, AppSpacing.md, AppSpacing.md,
          ),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: riskColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(suggestion.cropIcon, style: const TextStyle(fontSize: 22)),
            ),
          ),
          title: Text(
            suggestion.cropName,
            style: AppTypography.titleMedium,
          ),
          subtitle: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  suggestion.riskLevel.toUpperCase(),
                  style: AppTypography.caption.copyWith(
                    color: riskColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  suggestion.riskTitle,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          trailing: Icon(
            suggestion.riskLevel == 'high'
                ? Icons.warning_amber
                : suggestion.riskLevel == 'medium'
                    ? Icons.info_outline
                    : Icons.check_circle_outline,
            color: riskColor,
          ),
          children: [
            Text(
              suggestion.riskDescription,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Best Action
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: AppRadius.radiusSm,
              ),
              child: Row(
                children: [
                  const Icon(Icons.bolt, size: 16, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      suggestion.bestAction,
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (suggestion.warnings.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              ...suggestion.warnings.map((w) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber, size: 14, color: AppColors.riskMedium),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        w,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.riskMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ],

            const SizedBox(height: AppSpacing.sm),
            ...suggestion.recommendations.map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle_outline, size: 14, color: AppColors.riskLow),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(r, style: AppTypography.caption),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildSeasonalTip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: AppRadius.radiusMd,
      ),
      child: Row(
        children: [
          const Icon(Icons.tips_and_updates, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Seasonal Tip', style: AppTypography.labelLarge),
                const SizedBox(height: 2),
                Text(
                  _summary!.farmingTip,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getWeatherIcon(String condition) {
    switch (condition) {
      case 'clear': return Icons.wb_sunny;
      case 'cloudy': return Icons.cloud;
      case 'rainy': return Icons.grain;
      case 'stormy': return Icons.thunderstorm;
      case 'snowy': return Icons.ac_unit;
      case 'foggy': return Icons.foggy;
      default: return Icons.wb_cloudy;
    }
  }

  Color _getRiskColor(String level) {
    switch (level) {
      case 'high': return AppColors.riskHigh;
      case 'medium': return AppColors.riskMedium;
      case 'low': return AppColors.riskLow;
      default: return AppColors.textSecondary;
    }
  }

  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      setState(() => _hasLocationPermission = true);
      await _loadAdvisory();
    }
  }
}

class _WeatherStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _WeatherStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.onPrimary.withOpacity(0.8), size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.onPrimary.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}
