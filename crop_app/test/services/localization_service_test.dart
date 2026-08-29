import 'package:flutter_test/flutter_test.dart';
import 'package:cropshield_ai/services/localization_service.dart';

void main() {
  group('LocalizationService', () {
    late LocalizationService service;

    setUp(() {
      service = LocalizationService();
    });

    test('should initialize with English as default', () {
      expect(service.currentLanguage, 'en');
    });

    test('currentLocale should return Locale with current language', () {
      expect(service.currentLocale.languageCode, 'en');
    });

    test('supportedLanguages should contain all 8 Indian languages', () {
      expect(LocalizationService.supportedLanguages, contains('en'));
      expect(LocalizationService.supportedLanguages, contains('hi'));
      expect(LocalizationService.supportedLanguages, contains('bn'));
      expect(LocalizationService.supportedLanguages, contains('te'));
      expect(LocalizationService.supportedLanguages, contains('ta'));
      expect(LocalizationService.supportedLanguages, contains('mr'));
      expect(LocalizationService.supportedLanguages, contains('gu'));
      expect(LocalizationService.supportedLanguages, contains('kn'));
      expect(LocalizationService.supportedLanguages.length, 8);
    });

    test('getLanguageName should return correct names', () {
      expect(service.getLanguageName('en'), 'English');
      expect(service.getLanguageName('hi'), 'हिन्दी');
      expect(service.getLanguageName('unknown'), 'unknown');
    });

    test('supportedLanguages should have correct mappings', () {
      expect(LocalizationService.supportedLanguages['en'], 'English');
      expect(LocalizationService.supportedLanguages['hi'], 'हिन्दी');
    });
  });
}
