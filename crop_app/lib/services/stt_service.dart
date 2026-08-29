import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;

class STTService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  bool _isListening = false;

  bool get isInitialized => _isInitialized;
  bool get isListening => _isListening;

  Future<bool> init() async {
    try {
      _isInitialized = await _speechToText.initialize(
        onError: (error) {
          developer.log('STT error: ${error.errorMsg}', name: 'STTService');
          _isListening = false;
        },
        onStatus: (status) {
          developer.log('STT status: $status', name: 'STTService');
          if (status == 'done' || status == 'notListening') {
            _isListening = false;
          }
        },
      );

      if (_isInitialized) {
        developer.log('STT initialized successfully', name: 'STTService');
      } else {
        developer.log('STT initialization failed', name: 'STTService');
      }

      return _isInitialized;
    } catch (e) {
      developer.log('Error initializing STT: $e', name: 'STTService');
      return false;
    }
  }

  Future<void> startListening({
    required Function(String) onResult,
    String languageCode = 'en',
  }) async {
    if (!_isInitialized) {
      final initialized = await init();
      if (!initialized) return;
    }

    if (_isListening) return;

    try {
      String sttLanguage;
      switch (languageCode) {
        case 'hi':
          sttLanguage = 'hi-IN';
          break;
        case 'bn':
          sttLanguage = 'bn-IN';
          break;
        case 'te':
          sttLanguage = 'te-IN';
          break;
        case 'ta':
          sttLanguage = 'ta-IN';
          break;
        case 'mr':
          sttLanguage = 'mr-IN';
          break;
        case 'gu':
          sttLanguage = 'gu-IN';
          break;
        case 'kn':
          sttLanguage = 'kn-IN';
          break;
        default:
          sttLanguage = 'en-US';
      }

      await _speechToText.listen(
        onResult: (result) {
          if (result.recognizedWords.isNotEmpty) {
            onResult(result.recognizedWords);
          }
        },
        localeId: sttLanguage,
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          cancelOnError: true,
          partialResults: true,
        ),
      );

      _isListening = true;
      developer.log('STT listening started', name: 'STTService');
    } catch (e) {
      developer.log('Error starting STT: $e', name: 'STTService');
      _isListening = false;
    }
  }

  Future<void> stopListening() async {
    if (!_isListening) return;

    try {
      await _speechToText.stop();
      _isListening = false;
      developer.log('STT listening stopped', name: 'STTService');
    } catch (e) {
      developer.log('Error stopping STT: $e', name: 'STTService');
    }
  }

  void dispose() {
    _speechToText.cancel();
  }
}

final sttServiceProvider = Provider<STTService>((ref) {
  final service = STTService();
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

final sttListeningProvider = StateProvider<bool>((ref) => false);
