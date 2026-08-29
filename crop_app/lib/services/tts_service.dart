import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;

class TTSService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  String _currentLanguage = 'en-US';

  bool get isSpeaking => _isSpeaking;

  Future<void> init() async {
    try {
      await _flutterTts.setLanguage(_currentLanguage);
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
      });

      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
      });

      _flutterTts.setErrorHandler((msg) {
        _isSpeaking = false;
        developer.log('TTS error: $msg', name: 'TTSService');
      });

      developer.log('TTS initialized', name: 'TTSService');
    } catch (e) {
      developer.log('Error initializing TTS: $e', name: 'TTSService');
    }
  }

  Future<void> setLanguage(String languageCode) async {
    String ttsLanguage;
    switch (languageCode) {
      case 'hi':
        ttsLanguage = 'hi-IN';
        break;
      case 'bn':
        ttsLanguage = 'bn-IN';
        break;
      case 'te':
        ttsLanguage = 'te-IN';
        break;
      case 'ta':
        ttsLanguage = 'ta-IN';
        break;
      case 'mr':
        ttsLanguage = 'mr-IN';
        break;
      case 'gu':
        ttsLanguage = 'gu-IN';
        break;
      case 'kn':
        ttsLanguage = 'kn-IN';
        break;
      default:
        ttsLanguage = 'en-US';
    }
    _currentLanguage = ttsLanguage;
    await _flutterTts.setLanguage(ttsLanguage);
  }

  Future<void> speak(String text) async {
    if (text.isEmpty) return;

    try {
      if (_isSpeaking) {
        await stop();
      }
      await _flutterTts.speak(text);
    } catch (e) {
      developer.log('Error speaking: $e', name: 'TTSService');
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
    } catch (e) {
      developer.log('Error stopping TTS: $e', name: 'TTSService');
    }
  }

  Future<void> pause() async {
    try {
      await _flutterTts.pause();
    } catch (e) {
      developer.log('Error pausing TTS: $e', name: 'TTSService');
    }
  }

  void dispose() {
    _flutterTts.stop();
  }
}

final ttsServiceProvider = Provider<TTSService>((ref) {
  final service = TTSService();
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Sets the TTS language based on saved voice language preference
final ttsLanguageInitProvider = FutureProvider<void>((ref) async {
  final tts = ref.watch(ttsServiceProvider);
  // Delay to ensure TTS is initialized
  await Future.delayed(const Duration(milliseconds: 500));
});

final ttsSpeakingProvider = StateProvider<bool>((ref) => false);
