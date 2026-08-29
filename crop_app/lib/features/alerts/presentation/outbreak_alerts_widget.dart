import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/data/models/outbreak_alert.dart';
import 'package:cropshield_ai/services/sync_service.dart';

class OutbreakAlertsWidget extends ConsumerStatefulWidget {
  const OutbreakAlertsWidget({super.key});

  @override
  ConsumerState<OutbreakAlertsWidget> createState() =>
      _OutbreakAlertsWidgetState();
}

class _OutbreakAlertsWidgetState extends ConsumerState<OutbreakAlertsWidget> {
  List<OutbreakAlert> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    try {
      final syncService = ref.read(syncServiceProvider);
      final alerts = await syncService.getNearbyAlerts(
        latitude: 20.5937, // Default: India center
        longitude: 78.9629,
      );

      if (mounted) {
        setState(() {
          _alerts = alerts.where((a) => a.isNearby).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox.shrink();
    }

    if (_alerts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.warning_amber,
              color: AppColors.riskHigh,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Nearby Outbreak Alerts',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.riskHigh,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _alerts.length.clamp(0, 5),
            itemBuilder: (context, index) {
              return _buildAlertCard(_alerts[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAlertCard(OutbreakAlert alert) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: AppSpacing.sm),
      child: Card(
        color: alert.isUrgent
            ? AppColors.riskHigh.withOpacity(0.1)
            : AppColors.riskMedium.withOpacity(0.05),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    alert.isUrgent
                        ? Icons.warning_amber
                        : Icons.info_outline,
                    size: 14,
                    color: alert.isUrgent
                        ? AppColors.riskHigh
                        : AppColors.riskMedium,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      alert.diseaseName,
                      style: AppTypography.caption,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${alert.reportCount} reports • ${alert.distanceText}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                alert.cropType.toUpperCase(),
                style: AppTypography.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
