import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/data/models/diagnosis_result.dart';
import 'package:cropshield_ai/data/models/remedy.dart';
import 'package:cropshield_ai/services/knowledge_base_service.dart';
import 'package:go_router/go_router.dart';

class AdvisoryScreen extends ConsumerStatefulWidget {
  final DiagnosisResult diagnosisResult;

  const AdvisoryScreen({super.key, required this.diagnosisResult});

  @override
  ConsumerState<AdvisoryScreen> createState() => _AdvisoryScreenState();
}

class _AdvisoryScreenState extends ConsumerState<AdvisoryScreen> {
  List<Remedy> _remedies = [];
  List<String> _preventionTips = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAdvisory();
  }

  Future<void> _loadAdvisory() async {
    try {
      final kbService = ref.read(knowledgeBaseServiceProvider);
      
      // Load knowledge base if not already loaded
      if (!kbService.isLoaded) {
        await kbService.loadKnowledgeBase();
      }

      final remedies = kbService.getRemedies(
        cropType: widget.diagnosisResult.cropType,
        diseaseName: widget.diagnosisResult.diseaseName,
      );

      final preventionTips = kbService.getPreventionTips(
        cropType: widget.diagnosisResult.cropType,
        diseaseName: widget.diagnosisResult.diseaseName,
      );

      if (mounted) {
        setState(() {
          _remedies = remedies;
          _preventionTips = preventionTips;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Treatment Advisory'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Diagnosis Summary
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.bug_report,
                                color: _getRiskColor(widget.diagnosisResult.riskLevel),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  widget.diagnosisResult.diseaseName,
                                  style: AppTypography.headlineMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Crop: ${widget.diagnosisResult.cropType.toUpperCase()}',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            'Confidence: ${(widget.diagnosisResult.confidence * 100).toStringAsFixed(1)}%',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Remedies Section
                  if (_remedies.isNotEmpty) ...[
                    Text(
                      'Recommended Treatments',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    // Organic Remedies
                    if (_remedies.any((r) => r.isOrganic)) ...[
                      _buildSectionHeader('Organic Remedies', Icons.eco, AppColors.success),
                      const SizedBox(height: AppSpacing.sm),
                      ..._remedies
                          .where((r) => r.isOrganic)
                          .map((remedy) => _buildRemedyCard(remedy)),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // Chemical Remedies
                    if (_remedies.any((r) => !r.isOrganic)) ...[
                      _buildSectionHeader('Chemical Remedies', Icons.science, AppColors.info),
                      const SizedBox(height: AppSpacing.sm),
                      ..._remedies
                          .where((r) => !r.isOrganic)
                          .map((remedy) => _buildRemedyCard(remedy)),
                    ],
                  ] else ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 48,
                              color: AppColors.textDisabled,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'No specific remedies found in database',
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Consult your local agricultural expert for advice.',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textDisabled,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Prevention Tips
                  if (_preventionTips.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _buildSectionHeader('Prevention Tips', Icons.shield, AppColors.primary),
                    const SizedBox(height: AppSpacing.sm),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _preventionTips.map((tip) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 20,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: AppTypography.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          )).toList(),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.xxl),

                  // Safety Disclaimer
                  Card(
                    color: AppColors.warning.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.warning_amber,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'This is AI-assisted advice. Always confirm with your local agricultural expert or KVK before applying any treatment. Follow label instructions for chemical applications.',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: AppSpacing.sm),
        Text(
          title,
          style: AppTypography.titleMedium.copyWith(color: color),
        ),
      ],
    );
  }

  Widget _buildRemedyCard(Remedy remedy) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        onTap: () {
          context.push('/diagnosis/advisory/dosage', extra: remedy);
        },
        borderRadius: AppRadius.radiusMd,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      remedy.name,
                      style: AppTypography.titleMedium,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: AppColors.textDisabled,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Dosage: ${remedy.dosage}',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              // Show first 2 instructions as preview
              ...remedy.instructions.take(2).map(
                    (instruction) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(color: AppColors.primary)),
                          Expanded(
                            child: Text(
                              instruction,
                              style: AppTypography.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              if (remedy.instructions.length > 2)
                Text(
                  '+${remedy.instructions.length - 2} more steps',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
