import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/core/widgets/state_widgets.dart';
import 'package:cropshield_ai/data/local/local_database.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localDb = ref.watch(localDatabaseProvider);
    final scanHistory = localDb.getScanHistory();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan History'),
        actions: [
          if (scanHistory.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () {
                _showClearHistoryDialog(context, ref);
              },
            ),
        ],
      ),
      body: SafeArea(
        child: scanHistory.isEmpty
            ? _buildEmptyState(context)
            : _buildHistoryList(scanHistory),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return EmptyState(
      icon: Icons.history,
      title: 'No scans yet',
      subtitle: 'Start scanning crops to see history',
      actionLabel: 'Start Scanning',
      onAction: () => context.go('/'),
    );
  }

  Widget _buildHistoryList(List<Map<String, dynamic>> history) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final record = history[index];
        return _HistoryCard(record: record);
      },
    );
  }

  void _showClearHistoryDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text(
          'Are you sure you want to clear all scan history? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final localDb = ref.read(localDatabaseProvider);
              await localDb.clearScanHistory();
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final Map<String, dynamic> record;

  const _HistoryCard({required this.record});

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

  @override
  Widget build(BuildContext context) {
    final timestamp = record['timestamp'] != null
        ? DateTime.parse(record['timestamp'])
        : DateTime.now();
    final formattedDate = DateFormat('MMM d, y • h:mm a').format(timestamp);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            // Crop Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: AppRadius.radiusSm,
              ),
              child: Center(
                child: Text(
                  _getCropIcon(record['cropType'] ?? ''),
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record['diseaseName'] ?? 'Unknown',
                    style: AppTypography.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${record['cropType']?.toUpperCase() ?? ''} • ${(record['confidence'] * 100).toStringAsFixed(1)}%',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formattedDate,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textDisabled,
                    ),
                  ),
                ],
              ),
            ),
            // Risk Badge
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: _getRiskColor(record['riskLevel'] ?? '').withOpacity(0.1),
                borderRadius: AppRadius.radiusSm,
              ),
              child: Text(
                (record['riskLevel'] ?? '').toUpperCase(),
                style: AppTypography.caption.copyWith(
                  color: _getRiskColor(record['riskLevel'] ?? ''),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCropIcon(String cropType) {
    switch (cropType.toLowerCase()) {
      case 'rice':
        return '🌾';
      case 'wheat':
        return '🌿';
      case 'cotton':
        return '☁️';
      case 'tomato':
        return '🍅';
      case 'potato':
        return '🥔';
      case 'chilli':
        return '🌶️';
      case 'sugarcane':
        return '🎋';
      case 'maize':
        return '🌽';
      default:
        return '🌱';
    }
  }
}
