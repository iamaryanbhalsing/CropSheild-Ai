import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/core/theme/theme_provider.dart';
import 'package:cropshield_ai/services/localization_service.dart';
import 'package:cropshield_ai/services/tts_service.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(currentLanguageProvider);
    final voiceLanguage = ref.watch(voiceLanguageProvider);
    final localizationService = ref.watch(localizationServiceProvider);
    final isDarkMode = ref.watch(themeProvider) == ThemeMode.dark;
    final autoPlayVoice = ref.watch(autoPlayVoiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // Language Section
            _SettingsSection(
              title: 'Language',
              children: [
                _SettingsTile(
                  icon: Icons.language,
                  title: 'App Language',
                  subtitle: '${localizationService.getLanguageFlag(currentLanguage)} ${localizationService.getLanguageName(currentLanguage)}',
                  onTap: () {
                    _showLanguagePicker(context, ref, isVoice: false);
                  },
                ),
                _SettingsTile(
                  icon: Icons.record_voice_over,
                  title: 'Voice Language',
                  subtitle: '${localizationService.getLanguageFlag(voiceLanguage)} ${localizationService.getLanguageName(voiceLanguage)}',
                  onTap: () {
                    _showLanguagePicker(context, ref, isVoice: true);
                  },
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Voice Settings
            _SettingsSection(
              title: 'Voice Guidance',
              children: [
                _SettingsTile(
                  icon: Icons.volume_up,
                  title: 'Test Voice',
                  subtitle: 'Play a test message',
                  onTap: () async {
                    final tts = ref.read(ttsServiceProvider);
                    await tts.speak('Welcome to CropShield AI. Detect early, treat precisely.');
                  },
                ),
                SwitchListTile(
                  title: const Text('Auto-play Voice'),
                  subtitle: const Text('Automatically read results aloud'),
                  value: autoPlayVoice,
                  onChanged: (value) {
                    ref.read(autoPlayVoiceProvider.notifier).toggle();
                  },
                  secondary: const Icon(Icons.record_voice_over),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Display Section
            _SettingsSection(
              title: 'Display',
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Use dark theme'),
                  value: isDarkMode,
                  onChanged: (value) {
                    ref.read(themeProvider.notifier).toggleTheme();
                  },
                  secondary: const Icon(Icons.dark_mode),
                ),
                _SettingsTile(
                  icon: Icons.text_fields,
                  title: 'Text Size',
                  subtitle: 'Default',
                  onTap: () {
                    // TODO: Text size settings
                  },
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Data Section
            _SettingsSection(
              title: 'Data & Privacy',
              children: [
                _SettingsTile(
                  icon: Icons.privacy_tip,
                  title: 'Privacy & Data Sharing',
                  subtitle: 'Control what data is shared',
                  onTap: () {
                    context.push('/settings/privacy');
                  },
                ),
                _SettingsTile(
                  icon: Icons.storage,
                  title: 'Clear Scan History',
                  subtitle: 'Remove all saved scans',
                  onTap: () {
                    // TODO: Clear history
                  },
                ),
                _SettingsTile(
                  icon: Icons.cloud_off,
                  title: 'Offline Mode',
                  subtitle: 'Always enabled for core features',
                  onTap: () {
                    // TODO: Offline settings
                  },
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // About Section
            _SettingsSection(
              title: 'About',
              children: [
                _SettingsTile(
                  icon: Icons.info_outline,
                  title: 'App Version',
                  subtitle: '1.0.0 (Phase 5)',
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: Icons.privacy_tip,
                  title: 'Privacy Policy',
                  subtitle: 'How we protect your data',
                  onTap: () {
                    context.push('/settings/privacy-policy');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref, {required bool isVoice}) {
    final currentLanguage = ref.read(currentLanguageProvider);
    final voiceLanguage = ref.read(voiceLanguageProvider);
    final selectedCode = isVoice ? voiceLanguage : currentLanguage;
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isVoice ? 'Select Voice Language' : 'Select App Language',
              style: AppTypography.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: LocalizationService.supportedLanguages.entries.map(
                  (entry) => RadioListTile<String>(
                    title: Text('${LocalizationService.languageFlags[entry.key] ?? '🌐'} ${entry.value}'),
                    subtitle: Text(entry.key.toUpperCase()),
                    value: entry.key,
                    groupValue: selectedCode,
                    onChanged: (value) async {
                      if (value != null) {
                        if (isVoice) {
                          ref.read(voiceLanguageProvider.notifier).state = value;
                          await ref.read(localizationServiceProvider).setVoiceLanguage(value);
                          await ref.read(ttsServiceProvider).setLanguage(value);
                        } else {
                          ref.read(currentLanguageProvider.notifier).state = value;
                          await ref.read(localizationServiceProvider).setLanguage(value);
                        }
                        
                        if (context.mounted) {
                          Navigator.pop(context);
                        }
                      }
                    },
                  ),
                ).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
