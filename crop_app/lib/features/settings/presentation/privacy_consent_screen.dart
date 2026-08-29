import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/data/local/local_database.dart';

class PrivacyConsentScreen extends ConsumerStatefulWidget {
  const PrivacyConsentScreen({super.key});

  @override
  ConsumerState<PrivacyConsentScreen> createState() =>
      _PrivacyConsentScreenState();
}

class _PrivacyConsentScreenState extends ConsumerState<PrivacyConsentScreen> {
  bool _shareDiseaseReports = true;
  bool _shareLocationData = true;
  bool _hasConsented = false;

  @override
  void initState() {
    super.initState();
    _loadConsentStatus();
  }

  void _loadConsentStatus() {
    final localDb = ref.read(localDatabaseProvider);
    final consented = localDb.getSetting('privacy_consented') ?? false;
    setState(() => _hasConsented = consented);
  }

  Future<void> _saveConsent() async {
    final localDb = ref.read(localDatabaseProvider);
    await localDb.saveSetting('privacy_consented', true);
    await localDb.saveSetting('share_disease_reports', _shareDiseaseReports);
    await localDb.saveSetting('share_location_data', _shareLocationData);

    setState(() => _hasConsented = true);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Privacy preferences saved'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Data Sharing'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Icon(
              Icons.privacy_tip,
              size: 64,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Your Privacy Matters',
              style: AppTypography.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'CropShield AI is designed with privacy-first principles. '
              'All diagnosis happens on your device. You control what data is shared.',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // On-device Processing
            _PrivacyFeature(
              icon: Icons.phone_android,
              title: 'On-Device Processing',
              description: 'All disease detection happens locally on your phone. '
                  'Your images never leave your device.',
              isProtected: true,
            ),

            const SizedBox(height: AppSpacing.md),

            // Data Sharing Options
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Community Data Sharing',
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Help protect other farmers by sharing anonymized disease reports. '
                      'This enables regional outbreak alerts and heatmaps.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SwitchListTile(
                      title: const Text('Share Disease Reports'),
                      subtitle: const Text('Anonymized disease detection results'),
                      value: _shareDiseaseReports,
                      onChanged: (value) {
                        setState(() => _shareDiseaseReports = value);
                      },
                      contentPadding: EdgeInsets.zero,
                    ),
                    SwitchListTile(
                      title: const Text('Share Coarse Location'),
                      subtitle: const Text('~1km grid cell for regional alerts'),
                      value: _shareLocationData,
                      onChanged: (value) {
                        setState(() => _shareLocationData = value);
                      },
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // What we DON'T share
            Card(
              color: AppColors.riskLow.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: AppColors.riskLow,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'We Never Share:',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.riskLow,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _NeverSharedItem('Your photos or images'),
                    _NeverSharedItem('Your exact location'),
                    _NeverSharedItem('Your personal identity'),
                    _NeverSharedItem('Your field boundaries'),
                  ],
                ),
            ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Consent Button
            if (!_hasConsented)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveConsent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  ),
                  child: const Text(
                    'Save Preferences',
                    style: AppTypography.labelLarge,
                  ),
                ),
              ),

            if (_hasConsented)
              Card(
                color: AppColors.primary.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Your preferences have been saved. You can change them anytime.',
                          style: AppTypography.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: AppSpacing.md),

            // Learn More
            TextButton(
              onPressed: () {
                // TODO: Show full privacy policy
              },
              child: const Text('Read Full Privacy Policy'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isProtected;

  const _PrivacyFeature({
    required this.icon,
    required this.title,
    required this.description,
    this.isProtected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              icon,
              size: 32,
              color: isProtected ? AppColors.riskLow : AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodySmall,
                  ),
                  Text(
                    description,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isProtected)
              Icon(
                Icons.lock,
                color: AppColors.riskLow,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }
}

class _NeverSharedItem extends StatelessWidget {
  final String text;

  const _NeverSharedItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 28, bottom: 4),
      child: Text(
        '• $text',
        style: AppTypography.bodySmall,
      ),
    );
  }
}
