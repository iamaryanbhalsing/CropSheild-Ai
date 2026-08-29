import 'package:flutter/material.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/services/risk_prediction_service.dart';

class RiskBadge extends StatelessWidget {
  final RiskPrediction prediction;

  const RiskBadge({super.key, required this.prediction});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _getRiskColor().withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getRiskIcon(),
                  color: _getRiskColor(),
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Risk Level: ${prediction.overallRisk.toUpperCase()}',
                    style: AppTypography.titleMedium.copyWith(
                      color: _getRiskColor(),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: _getRiskColor().withOpacity(0.2),
                    borderRadius: AppRadius.radiusSm,
                  ),
                  child: Text(
                    prediction.isWeatherBased ? 'Weather-enhanced' : 'Vision only',
                    style: AppTypography.caption.copyWith(
                      color: _getRiskColor(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // Risk score bar
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: prediction.riskScore,
                    backgroundColor: AppColors.muted,
                    valueColor: AlwaysStoppedAnimation<Color>(_getRiskColor()),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${(prediction.riskScore * 100).round()}%',
                  style: AppTypography.labelLarge.copyWith(
                    color: _getRiskColor(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // Explanation
            Text(
              prediction.explanation,
              style: AppTypography.bodySmall,
            ),
            // Risk factors
            if (prediction.riskFactors.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: prediction.riskFactors.map((factor) {
                  return Chip(
                    label: Text(
                      factor,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    backgroundColor: AppColors.muted,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            ],
            // Recommendations
            if (prediction.recommendations.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                'Recommendations:',
                style: AppTypography.labelLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              ...prediction.recommendations.map((rec) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          rec,
                          style: AppTypography.bodySmall,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Color _getRiskColor() {
    switch (prediction.overallRisk.toLowerCase()) {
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

  IconData _getRiskIcon() {
    switch (prediction.overallRisk.toLowerCase()) {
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
}
