import 'package:flutter/material.dart';
import 'package:cropshield_ai/core/constants/constants.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CropShield AI Privacy Policy',
              style: AppTypography.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Last updated: August 2026',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSection(
              'Our Commitment to Privacy',
              'CropShield AI is designed with a privacy-first approach. We believe farmers should have '
              'complete control over their data. All disease detection happens entirely on your device — '
              'your crop images never leave your phone.',
            ),
            _buildSection(
              'Data We Process On-Device',
              '• Camera images for disease detection\n'
              '• Image analysis results\n'
              '• Weather data for risk assessment\n'
              '• Scan history stored locally',
            ),
            _buildSection(
              'Data You Choose to Share',
              'When you enable community data sharing (optional), we receive:\n\n'
              '• Anonymized disease detection results (crop type, disease name, severity)\n'
              '• Coarse location (~1km grid cell) for regional alerts\n'
              '• Timestamp of the report',
            ),
            _buildSection(
              'What We Never Collect',
              '• Your photos or images\n'
              '• Your exact GPS coordinates\n'
              '• Your personal identity\n'
              '• Your field boundaries\n'
              '• Any data from your phone beyond the app',
            ),
            _buildSection(
              'How Shared Data Is Used',
              'Anonymized reports are aggregated to:\n\n'
              '• Generate regional disease outbreak heatmaps\n'
              '• Provide early warning alerts to nearby farmers\n'
              '• Help agricultural authorities monitor crop health trends\n'
              '• Improve disease prediction models',
            ),
            _buildSection(
              'Data Storage & Security',
              '• All on-device data is stored locally using Hive database\n'
              '• Shared data is transmitted over encrypted HTTPS connections\n'
              '• Backend data is aggregated and anonymized\n'
              '• We never store identifiable information on our servers',
            ),
            _buildSection(
              'Your Rights',
              'You can at any time:\n\n'
              '• Disable community data sharing in Settings\n'
              '• Clear all local scan history\n'
              '• Delete the app to remove all on-device data\n'
              '• Request information about any aggregated data',
            ),
            _buildSection(
              'Third-Party Services',
              '• Open-Meteo: Weather data (no API key, anonymized location queries)\n'
              '• No analytics or tracking services\n'
              '• No advertising SDKs',
            ),
            _buildSection(
              'Children\'s Privacy',
              'CropShield AI is not directed at children under 13. We do not knowingly collect '
              'data from children.',
            ),
            _buildSection(
              'Changes to This Policy',
              'We may update this privacy policy from time to time. Changes will be announced '
              'in the app with the updated date.',
            ),
            _buildSection(
              'Contact Us',
              'For privacy-related questions, contact the Sudo_Rootkit team through the '
              'SIH26131 project channels.',
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            content,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
