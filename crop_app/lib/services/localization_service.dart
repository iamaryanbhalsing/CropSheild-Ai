import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService {
  static const String _languageKey = 'app_language';
  static const String _voiceLanguageKey = 'voice_language';
  String _currentLanguage = 'en';
  String _voiceLanguage = 'en';

  String get currentLanguage => _currentLanguage;
  String get voiceLanguage => _voiceLanguage;

  Locale get currentLocale => Locale(_currentLanguage);

  static const Map<String, String> supportedLanguages = {
    'en': 'English',
    'hi': 'हिन्दी',
    'bn': 'বাংলা',
    'te': 'తెలుగు',
    'ta': 'தமிழ்',
    'mr': 'मराठी',
    'gu': 'ગુજરાતી',
    'kn': 'ಕನ್ನಡ',
  };

  static const Map<String, String> languageFlags = {
    'en': '🇬🇧',
    'hi': '🇮🇳',
    'bn': '🇧🇩',
    'te': '🇮🇳',
    'ta': '🇮🇳',
    'mr': '🇮🇳',
    'gu': '🇮🇳',
    'kn': '🇮🇳',
  };

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString(_languageKey) ?? 'en';
    _voiceLanguage = prefs.getString(_voiceLanguageKey) ?? 'en';
  }

  Future<void> setLanguage(String languageCode) async {
    if (!supportedLanguages.containsKey(languageCode)) return;

    _currentLanguage = languageCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  Future<void> setVoiceLanguage(String languageCode) async {
    if (!supportedLanguages.containsKey(languageCode)) return;

    _voiceLanguage = languageCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_voiceLanguageKey, languageCode);
  }

  String getLanguageName(String code) {
    return supportedLanguages[code] ?? code;
  }

  String getLanguageFlag(String code) {
    return languageFlags[code] ?? '🌐';
  }
}

final localizationServiceProvider = Provider<LocalizationService>((ref) {
  return LocalizationService();
});

final localizationInitProvider = FutureProvider<void>((ref) async {
  final service = ref.watch(localizationServiceProvider);
  await service.init();
});

final currentLanguageProvider = StateProvider<String>((ref) {
  final service = ref.watch(localizationServiceProvider);
  return service.currentLanguage;
});

final voiceLanguageProvider = StateProvider<String>((ref) {
  final service = ref.watch(localizationServiceProvider);
  return service.voiceLanguage;
});
