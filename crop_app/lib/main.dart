import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:camera/camera.dart';
import 'app.dart';
import 'data/local/local_database.dart';
import 'services/ml_service.dart';
import 'services/knowledge_base_service.dart';
import 'services/localization_service.dart';
import 'services/tts_service.dart';
import 'services/stt_service.dart';

late List<CameraDescription> cameras;

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        debugPrint('FlutterError: ${details.exceptionAsString()}');
      };

      // Initialize cameras — skip on web (no functional web impl)
      cameras = [];
      if (!kIsWeb) {
        try {
          cameras = await availableCameras();
        } catch (e) {
          debugPrint('Error initializing cameras: $e');
          cameras = [];
        }
      }

      // Initialize Hive for offline storage
      try {
        await Hive.initFlutter();
      } catch (e) {
        debugPrint('Hive.initFlutter failed: $e');
      }

      // Initialize local database
      final localDb = LocalDatabaseService();
      try {
        await localDb.init();
      } catch (e) {
        debugPrint('LocalDatabase init failed: $e');
      }

      // Initialize ML service
      final mlService = MLService();
      try {
        await mlService.loadModel();
      } catch (e) {
        debugPrint('Error loading ML model: $e');
      }

      // Initialize Knowledge Base service
      final kbService = KnowledgeBaseService();
      try {
        await kbService.loadKnowledgeBase();
      } catch (e) {
        debugPrint('Error loading knowledge base: $e');
      }

      // Initialize Localization service
      final localizationService = LocalizationService();
      try {
        await localizationService.init();
      } catch (e) {
        debugPrint('Localization init failed: $e');
      }

      // Initialize TTS service
      final ttsService = TTSService();
      try {
        await ttsService.init();
      } catch (e) {
        debugPrint('TTS init failed: $e');
      }

      // Initialize STT service
      final sttService = STTService();
      try {
        await sttService.init();
      } catch (e) {
        debugPrint('STT init failed: $e');
      }

      runApp(
        ProviderScope(
          overrides: [
            localDatabaseProvider.overrideWithValue(localDb),
            mlServiceProvider.overrideWithValue(mlService),
            knowledgeBaseServiceProvider.overrideWithValue(kbService),
            localizationServiceProvider.overrideWithValue(localizationService),
            ttsServiceProvider.overrideWithValue(ttsService),
            sttServiceProvider.overrideWithValue(sttService),
          ],
          child: const CropShieldApp(),
        ),
      );
    },
    (error, stack) {
      debugPrint('Uncaught error: $error');
      debugPrint(stack.toString());
    },
  );
}
