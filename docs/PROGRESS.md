# CropShield AI - Development Progress

> **Team:** Sudo_Rootkit | **Problem ID:** SIH26131
> **Last Updated:** 2026-08-27
> **Test Status:** 110/110 passing, 0 compile errors

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Environment & Constraints](#environment--constraints)
3. [Tech Stack](#tech-stack)
4. [Phase 0 - Foundation](#phase-0---foundation)
5. [Phase 1 - Core Detection](#phase-1---core-detection)
6. [Phase 2 - Knowledge Base](#phase-2---knowledge-base)
7. [Phase 3 - Voice & Localization](#phase-3---voice--localization)
8. [Phase 4 - Weather & Risk](#phase-4---weather--risk)
9. [Phase 5 - Community Reporting](#phase-5---community-reporting)
10. [Phase 6 - Polish](#phase-6---polish)
11. [ML Training Pipeline](#ml-training-pipeline)
12. [Cross-Platform Web Fix](#cross-platform-web-fix)
13. [8-Language Voice Support](#8-language-voice-support)
14. [File Map](#file-map)
15. [Known Issues & Warnings](#known-issues--warnings)
16. [Architecture Decisions](#architecture-decisions)
17. [How to Run](#how-to-run)
18. [Remaining Work](#remaining-work)

---

## Project Overview

CropShield AI is a mobile-first, offline-capable crop disease detection app for Indian farmers. It uses on-device ML (TFLite) to diagnose crop diseases from leaf images, provides treatment recommendations, community disease outbreak reporting with heatmaps, and weather-based crop advisories.

**10 supported crops:** Rice, Wheat, Cotton, Tomato, Potato, Chilli, Sugarcane, Maize, Orange, Pomegranate

**36 disease classes** across all crops, with detailed descriptions and treatment remedies.

---

## Environment & Constraints

| Item | Status |
|------|--------|
| **Flutter** | 3.47.1 stable at `C:\flutter` (not on PATH — always use `C:\flutter\bin\flutter.bat`) |
| **Android SDK** | NOT installed — app runs on Chrome (`-d chrome`) or Windows desktop |
| **Python** | 3.12.10, pip 25.0.1 |
| **TensorFlow** | 2.21.0 (CPU only — no native GPU support on Windows for TF>=2.11) |
| **NVIDIA GPU** | RTX 4050 Laptop (6GB VRAM) present but no CUDA toolkit — GPU training not possible |
| **Kaggle** | Credentials not set up — real datasets require `~/.kaggle/kaggle.json` |
| **Test timeout** | 85+ tests exceed 5-minute limit — run subsets with `test/models/ test/services/` |

---

## Tech Stack

### Flutter App (Frontend)
- **Flutter** 3.47.1 stable
- **State Management:** Riverpod 2.6.1
- **Local Storage:** Hive 2.2.3 (boxes: settings, scan_history, weather_cache)
- **Navigation:** GoRouter 14.8.1 (with ShellRoute for bottom nav tabs)
- **ML:** TFLite Flutter 0.10.4 (dynamic import, graceful fallback to mock)
- **Camera:** camera 0.10.6, image_picker 1.0.7
- **Voice:** flutter_tts 3.8.5, speech_to_text 6.6.0
- **Location:** geolocator 13.0.4, permission_handler 11.4.0
- **Networking:** dio 5.4.1, connectivity_plus 5.0.2
- **i18n:** flutter_localizations + AppLocalizations (8 ARB files, 94 strings each)

### ML Training Pipeline (Python)
- **TensorFlow** 2.21.0, Keras, NumPy
- **Model:** MobileNetV2 transfer learning (ImageNet pretrained)
- **Training:** Two-phase (5 head freeze + 8 fine-tune epochs)
- **Export:** TFLite with dynamic range quantization (2.8 MB)
- **Data:** Synthetic (3,600 images, 36 classes) — real datasets require Kaggle setup

### Backend (Python)
- **FastAPI** with uvicorn
- **SQLite** via SQLAlchemy + aiosqlite
- **Endpoints:** `/api/v1/diagnose`, `/api/v1/reports`, `/api/v1/heatmaps`, `/api/v1/weather`

### Design Tokens
- **Primary:** `#15803D` (green)
- **Accent:** `#A16207` (amber/brown)
- **Background:** `#F0FDF4`
- **Font:** Inter
- **Border Radius:** AppRadius (xs=4, sm=8, md=12, lg=16, xl=24, full=999)
- **Spacing:** AppSpacing (xs=4, sm=8, md=12, lg=16, xl=24, xxl=32)

---

## Phase 0 - Foundation

**Goal:** Project structure, theme, navigation, local storage

### Created Files
| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point, initializes Hive + all services |
| `lib/app.dart` | MaterialApp.router with theme, locale, l10n delegates (8 locales) |
| `lib/core/constants/app_colors.dart` | Color constants |
| `lib/core/constants/app_typography.dart` | Text styles |
| `lib/core/constants/app_spacing.dart` | Spacing/sizing constants |
| `lib/core/constants/app_radius.dart` | Border radius constants |
| `lib/core/navigation/app_router.dart` | GoRouter with 4-tab ShellRoute |
| `lib/core/navigation/main_scaffold.dart` | Bottom navigation shell |
| `lib/core/theme/app_theme.dart` | Light + dark ThemeData |
| `lib/core/network/connectivity_service.dart` | Connectivity monitoring |
| `lib/core/widgets/state_widgets.dart` | Reusable LoadingState, EmptyState, ErrorState, SkeletonLoader |
| `lib/data/local/local_database.dart` | Hive box wrapper |
| `lib/data/models/crop_type.dart` | CropType with **10 crops** (was 8, added Orange + Pomegranate) |

---

## Phase 1 - Core Detection

**Goal:** Camera, crop selector, ML diagnosis, results screen, scan history

### Created Files
| File | Purpose |
|------|---------|
| `lib/features/diagnosis/presentation/diagnosis_screen.dart` | Home screen with hero, quick action cards |
| `lib/features/diagnosis/presentation/camera_screen.dart` | Camera capture with crop selector (**passes `Uint8List` bytes, not file path**) |
| `lib/features/diagnosis/presentation/diagnosis_result_screen.dart` | Result display (**uses `Image.memory()`, accepts `Uint8List`**) |
| `lib/features/history/presentation/history_screen.dart` | Scan history list |
| `lib/data/models/diagnosis_result.dart` | DiagnosisResult model with RiskLevel enum |
| `lib/services/ml_service.dart` | ML service (**accepts `Uint8List`, no `dart:io`**, real TFLite path + mock fallback) |

---

## Phase 2 - Knowledge Base

**Goal:** JSON knowledge base, remedy model, dosage calculator, advisory screen

### Created Files
| File | Purpose |
|------|---------|
| `assets/remedies_knowledge_base.json` | Full knowledge base for **10 crops** (was 8, added Orange + Pomegranate) |
| `lib/data/models/remedy.dart` | Remedy model with DosageCalculator |
| `lib/services/knowledge_base_service.dart` | Loads JSON, provides getRemediesForDisease |
| `lib/features/advisory/presentation/advisory_screen.dart` | Treatment advisory display |
| `lib/features/advisory/presentation/dosage_calculator_screen.dart` | Interactive dosage calculator |

---

## Phase 3 - Voice & Localization

**Goal:** TTS/STT, localization service, voice guidance widgets, settings screen

### Created Files
| File | Purpose |
|------|---------|
| `lib/services/tts_service.dart` | TTS with **8 Indic language** locale mapping |
| `lib/services/stt_service.dart` | STT with same 8 language support |
| `lib/services/localization_service.dart` | Language management (app language + voice language, both persisted) |
| `lib/features/voice/presentation/voice_guidance_widget.dart` | VoiceGuidanceButton + VoiceGuidanceBar |
| `lib/features/settings/presentation/settings_screen.dart` | Settings with separate App Language + Voice Language pickers |
| `lib/features/settings/presentation/privacy_consent_screen.dart` | Privacy consent with data sharing toggles |
| `lib/features/settings/presentation/privacy_policy_screen.dart` | Full privacy policy |
| `lib/l10n/app_en.arb` | English (94 strings) |
| `lib/l10n/app_hi.arb` | Hindi (94 strings) |
| `lib/l10n/app_bn.arb` | **Bengali** (94 strings) |
| `lib/l10n/app_te.arb` | **Telugu** (94 strings) |
| `lib/l10n/app_ta.arb` | **Tamil** (94 strings) |
| `lib/l10n/app_mr.arb` | **Marathi** (94 strings) |
| `lib/l10n/app_gu.arb` | **Gujarati** (94 strings) |
| `lib/l10n/app_kn.arb` | **Kannada** (94 strings) |

### Voice Language Support
| Code | Language | TTS Locale | STT Locale | UI Localization |
|------|----------|------------|------------|-----------------|
| `en` | English | `en-US` | `en-US` | Full |
| `hi` | हिन्दी | `hi-IN` | `hi-IN` | Full |
| `bn` | বাংলা | `bn-IN` | `bn-IN` | Full |
| `te` | తెలుగు | `te-IN` | `te-IN` | Full |
| `ta` | தமிழ் | `ta-IN` | `ta-IN` | Full |
| `mr` | मराठी | `mr-IN` | `mr-IN` | Full |
| `gu` | ગુજરાતી | `gu-IN` | `gu-IN` | Full |
| `kn` | ಕನ್ನಡ | `kn-IN` | `kn-IN` | Full |

---

## Phase 4 - Weather & Risk

**Goal:** Weather data, risk prediction, weather widget, risk badge

### Created Files
| File | Purpose |
|------|---------|
| `lib/data/models/weather_data.dart` | WeatherData model with risk indicators |
| `lib/services/weather_service.dart` | Open-Meteo API client with Hive caching (6hr TTL) |
| `lib/services/risk_prediction_service.dart` | Disease risk scoring (updated for all 10 crops) |
| `lib/features/weather/presentation/weather_widget.dart` | Weather info card |
| `lib/features/weather/presentation/risk_badge.dart` | Risk level badge |
| `lib/core/theme/theme_provider.dart` | ThemeNotifier + AutoPlayVoiceNotifier |

---

## Phase 5 - Community Reporting

**Goal:** Disease reports, sync service, heatmaps, outbreak alerts, privacy

### Created Files
| File | Purpose |
|------|---------|
| `lib/data/models/disease_report.dart` | DiseaseReport model with anonymization |
| `lib/data/models/outbreak_alert.dart` | OutbreakAlert model |
| `lib/services/sync_service.dart` | Submit/sync reports, getNearbyAlerts, getHeatmapData |
| `lib/features/heatmap/presentation/heatmap_screen.dart` | Animated heatmap |
| `lib/features/alerts/presentation/outbreak_alerts_widget.dart` | Outbreak alerts list |

---

## Phase 6 - Polish

### Completed
| Feature | Files | Description |
|---------|-------|-------------|
| Onboarding | `onboarding_screen.dart` | 4-page welcome flow, skip, animated transitions |
| State widgets | `state_widgets.dart` | Reusable LoadingState, EmptyState, ErrorState, SkeletonLoader |
| Weather Advisory | `weather_advisory_service.dart` | Crop-specific weather suggestions (updated for all 10 crops) |
| Weather Advisory UI | `weather_advisory_screen.dart` | Engaging UI with weather hero, risk banner, crop cards |
| Dark Mode Toggle | `theme_provider.dart` | Persists to Hive |
| Auto-play Voice Toggle | `theme_provider.dart` | Persists to Hive |

---

## ML Training Pipeline

### Directory Structure
```
D:\SIH\Prototype\Training Ai Model\
├── requirements.txt                  # Python deps (TF 2.21, tensorboard, etc.)
├── run_all.bat                       # Full pipeline runner (train → export → launch app)
├── scripts/
│   ├── download_dataset.py           # Download/merge datasets, normalize class names, split
│   ├── train_model.py                # MobileNetV2 transfer learning, two-phase training
│   ├── export_tflite.py              # TFLite conversion, dynamic range quantization, copy to Flutter
│   └── generate_synthetic_data.py    # Synthetic data generator (3,600 images, 36 classes)
├── data/                             # Training data
│   ├── train/                        # 2,520 images (70%)
│   ├── val/                          # 720 images (20%)
│   ├── test/                         # 360 images (10%)
│   └── labels.txt                    # 36 class labels
└── output/
    ├── crop_disease_model.keras      # Trained Keras model
    ├── crop_disease_model.h5         # HDF5 backup
    ├── model_info.json               # Model metadata
    ├── training_history.png          # Training curves plot
    └── tflite/
        ├── crop_disease_model.tflite # 2.8 MB quantized TFLite
        └── labels.txt                # Exported labels
```

### Pipeline Execution (Run All)
```bash
# From D:\SIH\Prototype\Training Ai Model\
run_all.bat
```
This runs: download → train → export → copy to Flutter assets → launch app on Chrome.

### Training Details
- **Architecture:** MobileNetV2 (ImageNet pretrained) + GlobalAveragePooling2D + Dense(256, relu) + Dropout(0.3) + Dense(36, softmax)
- **Phase 1:** Head layers only, 5 epochs, Adam(1e-3)
- **Phase 2:** Unfreeze top 30 layers, 8 epochs, Adam(1e-5)
- **Augmentation:** rotation, shift, shear, zoom, flip
- **Callbacks:** EarlyStopping, ReduceLROnPlateau, ModelCheckpoint, TensorBoard
- **Export:** Dynamic range quantization (weights uint8, activations float32)
- **Result on synthetic data:** 28% test accuracy (expected — random colored blobs, not real leaves)
- **Expected on real data:** 70-85%+

### 36 Disease Classes
```
rice_bacterial_blight, rice_leaf_blast, rice_brown_spot, rice_sheath_blight, rice_tungro, rice_healthy
wheat_brown_rust, wheat_yellow_rust, wheat_powdery_mildew, wheat_septoria, wheat_healthy
potato_early_blight, potato_late_blight, potato_healthy
maize_common_rust, maize_northern_leaf_blight, maize_gray_leaf_spot, maize_healthy
tomato_bacterial_spot, tomato_early_blight, tomato_late_blight, tomato_leaf_mold, tomato_septoria_leaf_spot, tomato_healthy
cotton_bacterial_blight, cotton_fusarium_wilt, cotton_healthy
chilli_bacterial_spot, chilli_anthracnose, chilli_healthy
sugarcane_red_rot, sugarcane_smut, sugarcane_healthy
orange_canker, orange_greening, orange_black_spot, orange_healthy
pomegranate_bacterial_blight, pomegranate_anthracnose, pomegranate_cercospora, pomegranate_alternaria, pomegranate_healthy
```

### Flutter ML Integration
- **`ml_service.dart`** accepts `Uint8List` image bytes (cross-platform, works on web)
- Labels loaded from `assets/models/labels.txt` via `rootBundle.loadString()`
- TFLite interpreter loaded dynamically via `tflite_flutter` (graceful fallback to mock on web)
- Mock inference: random probabilities boosted for crop-matching labels, normalized
- Each disease has: description, 4 treatment remedies, risk level calculation
- Comprehensive disease knowledge for all 10 crops hardcoded in `ml_service.dart`

### Flutter Assets
```
cropshield_ai/assets/models/
├── crop_disease_model.tflite    # 2.8 MB quantized model
└── labels.txt                    # 36 class labels
```

---

## Cross-Platform Web Fix

### Problem
The entire image pipeline used `dart:io` `File` class which doesn't exist on Flutter Web, causing `Unsupported operation: _Namespace` error when navigating to diagnosis results.

### Solution
Changed the entire image data flow from file system paths to in-memory byte arrays:

| File | Change |
|------|--------|
| `camera_screen.dart` | `XFile.readAsBytes()` → passes `Uint8List` instead of `photo.path` |
| `app_router.dart` | Routes `imageBytes` instead of `imagePath` |
| `ml_service.dart` | `diagnose()` accepts `Uint8List` instead of `File`, removed `dart:io` import entirely |
| `diagnosis_result_screen.dart` | Accepts `Uint8List`, uses `Image.memory()` instead of `Image.file()`, removed `dart:io` |

### Data Flow (After Fix)
```
CameraScreen → XFile.readAsBytes() → Uint8List
    → GoRouter extra: {imageBytes: Uint8List, cropType: String}
    → DiagnosisResultScreen receives Uint8List
    → Image.memory(imageBytes) for preview
    → MLService.diagnose(imageBytes: bytes, cropType: crop)
    → _preprocessImage() → mock/real inference → DiagnosisResult
```

---

## 8-Language Voice Support

### What Changed
- **PRD requires:** Minimum 8 Indian languages at launch with TTS for all guidance
- **Before:** Only `en` + `hi` ARB files, `supportedLanguages` map limited to 2
- **After:** All 8 languages have full UI localization (94 strings each) + TTS + STT

### Files Created/Updated
- 6 new ARB files: `app_bn.arb`, `app_te.arb`, `app_ta.arb`, `app_mr.arb`, `app_gu.arb`, `app_kn.arb`
- 6 generated Dart l10n files
- `localization_service.dart` — tracks both `currentLanguage` (app UI) and `voiceLanguage` (TTS), both persisted to SharedPreferences
- `app.dart` — all 8 locales in `supportedLocales`
- `settings_screen.dart` — separate App Language and Voice Language pickers with flag emojis
- `ml_service_test.dart` — updated for `Uint8List` signature
- `localization_service_test.dart` — updated to expect 8 languages

---

## File Map

### Flutter App Structure
```
lib/
├── main.dart                          # Entry point
├── app.dart                           # MaterialApp.router (8 locales)
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_typography.dart
│   │   ├── app_spacing.dart
│   │   └── app_radius.dart
│   ├── navigation/
│   │   ├── app_router.dart            # GoRouter (routes: /, /history, /settings, /heatmap, /camera, /diagnosis/result, /diagnosis/advisory, /diagnosis/advisory/dosage, /onboarding, /weather-advisory, /settings/privacy, /settings/privacy-policy)
│   │   └── main_scaffold.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── theme_provider.dart        # themeProvider, autoPlayVoiceProvider
│   ├── network/
│   │   └── connectivity_service.dart
│   └── widgets/
│       └── state_widgets.dart
├── data/
│   ├── local/
│   │   └── local_database.dart        # Hive boxes
│   └── models/
│       ├── crop_type.dart             # 10 crops
│       ├── diagnosis_result.dart
│       ├── remedy.dart
│       ├── weather_data.dart
│       ├── disease_report.dart
│       └── outbreak_alert.dart
├── services/
│   ├── ml_service.dart                # Uint8List input, 36 diseases, mock + real TFLite path
│   ├── knowledge_base_service.dart
│   ├── tts_service.dart               # 8 Indic languages
│   ├── stt_service.dart               # 8 Indic languages
│   ├── localization_service.dart      # app language + voice language providers
│   ├── weather_service.dart
│   ├── risk_prediction_service.dart   # 10 crops
│   ├── sync_service.dart
│   └── weather_advisory_service.dart  # 10 crops
├── features/
│   ├── diagnosis/presentation/
│   │   ├── diagnosis_screen.dart
│   │   ├── camera_screen.dart         # Uint8List bytes flow
│   │   └── diagnosis_result_screen.dart  # Image.memory(), Uint8List
│   ├── history/presentation/
│   │   └── history_screen.dart
│   ├── settings/presentation/
│   │   ├── settings_screen.dart       # App Language + Voice Language pickers
│   │   ├── privacy_consent_screen.dart
│   │   └── privacy_policy_screen.dart
│   ├── advisory/presentation/
│   │   ├── advisory_screen.dart
│   │   └── dosage_calculator_screen.dart
│   ├── weather/presentation/
│   │   ├── weather_widget.dart
│   │   └── risk_badge.dart
│   ├── weather_advisory/presentation/
│   │   └── weather_advisory_screen.dart
│   ├── heatmap/presentation/
│   │   └── heatmap_screen.dart
│   ├── alerts/presentation/
│   │   └── outbreak_alerts_widget.dart
│   ├── voice/presentation/
│   │   └── voice_guidance_widget.dart  # VoiceGuidanceButton + VoiceGuidanceBar
│   └── onboarding/presentation/
│       └── onboarding_screen.dart
├── l10n/
│   ├── app_en.arb                     # English (94 strings)
│   ├── app_hi.arb                     # Hindi
│   ├── app_bn.arb                     # Bengali
│   ├── app_te.arb                     # Telugu
│   ├── app_ta.arb                     # Tamil
│   ├── app_mr.arb                     # Marathi
│   ├── app_gu.arb                     # Gujarati
│   ├── app_kn.arb                     # Kannada
│   ├── app_localizations.dart         # Generated
│   ├── app_localizations_en.dart      # Generated
│   ├── app_localizations_hi.dart      # Generated
│   ├── app_localizations_bn.dart      # Generated
│   ├── app_localizations_te.dart      # Generated
│   ├── app_localizations_ta.dart      # Generated
│   ├── app_localizations_mr.dart      # Generated
│   ├── app_localizations_gu.dart      # Generated
│   └── app_localizations_kn.dart      # Generated
└── assets/
    ├── models/
    │   ├── crop_disease_model.tflite  # 2.8 MB quantized TFLite model
    │   └── labels.txt                 # 36 class labels
    ├── remedies_knowledge_base.json   # 10 crops
    └── voice_packs/
```

### ML Training Pipeline Structure
```
D:\SIH\Prototype\Training Ai Model\
├── requirements.txt
├── run_all.bat                        # train → export → copy → launch app
├── scripts/
│   ├── download_dataset.py            # Kaggle/HF datasets → merged → split
│   ├── train_model.py                 # MobileNetV2 transfer learning
│   ├── export_tflite.py               # TFLite + quantization + copy to Flutter
│   └── generate_synthetic_data.py     # Synthetic data for pipeline testing
├── data/
│   ├── train/                         # 2,520 images
│   ├── val/                           # 720 images
│   ├── test/                          # 360 images
│   └── labels.txt                     # 36 labels
└── output/
    ├── crop_disease_model.keras
    ├── model_info.json
    ├── training_history.png
    └── tflite/
        ├── crop_disease_model.tflite  # 2.8 MB
        └── labels.txt
```

### Backend Structure
```
cropshield-backend/
├── app/
│   ├── main.py
│   └── api/v1/
│       ├── router.py
│       └── endpoints/
│           ├── diagnose.py
│           ├── reports.py
│           ├── heatmaps.py
│           └── weather.py
└── requirements.txt
```

---

## Known Issues & Warnings

### Compile Errors: 0

### Tests: 110/110 passing
```
test/models/          → 50 passed (crop_type, diagnosis_result, disease_report, outbreak_alert, remedy, weather_data)
test/services/        → 60 passed (ml_service, risk_prediction, knowledge_base, localization, local_database, sync)
test/features/        → 15 passed (settings_screen, diagnosis_screen)
test/app_test.dart    → 6 passed
```

### Warnings (non-blocking)
- `_getRiskIcon` unused in `diagnosis_result_screen.dart`
- `_cacheAlerts` unused in `sync_service.dart`
- Unused imports: `dart:convert` in `sync_service.dart`, `weather_service.dart`
- Dead null-aware expressions in `weather_advisory_service.dart`

### Info-Level (cosmetic)
- ~80 `prefer_const_constructors` suggestions
- ~20 `deprecated_member_use` for `withOpacity` (should use `withValues()`)
- `deprecated_member_use` for `RadioListTile.groupValue`/`onChanged`

---

## Architecture Decisions

### State Management
- **Riverpod** for all state
- `StateNotifier` for mutable state (theme, auto-play voice)
- `Provider` for services
- `FutureProvider` for async operations

### Offline-First Pattern
1. All data stored in Hive boxes on device
2. Network calls guarded by `connectivityService.isConnected`
3. Sync service queues reports offline, syncs when online
4. Weather data cached with 6-hour TTL
5. ML model runs entirely on-device (TFLite)

### Cross-Platform Image Handling
- `dart:io` NOT used anywhere in `lib/` — fully web-compatible
- Images passed as `Uint8List` bytes through GoRouter `extra`
- Camera captures → `XFile.readAsBytes()` → `Uint8List`
- Display uses `Image.memory()` (works on all platforms)

### ML Service Architecture
- Abstract `MLServiceInterface` for testability
- Real path: load labels from assets → load TFLite model → preprocess bytes → run interpreter
- Mock path: generate random probabilities boosted for crop-matching labels
- `tflite_flutter` loaded dynamically — if unavailable (web), falls back to mock gracefully
- 36 disease classes with hardcoded descriptions and 4 remedies each

### Navigation
- GoRouter with ShellRoute for bottom navigation
- Router reads `onboarding_completed` from Hive
- Routes pass data via `extra` (not URL params) for complex objects

---

## How to Run

### Prerequisites
- Flutter 3.47.1 at `C:\flutter`
- Python 3.12+ with TensorFlow 2.21 (`pip install -r requirements.txt`)

### Quick Start
```bash
# Option 1: Run app only (from CropShield-AI-EndUser)
D:\SIH\Prototype\CropShield-AI-EndUser\CropShield-AI\run_app.bat

# Option 2: Run full stack (backend + app)
D:\SIH\Prototype\CropShield-AI-EndUser\CropShield-AI\run_all.bat

# Option 3: Run ML pipeline then app
D:\SIH\Prototype\Training Ai Model\run_all.bat
```

### Manual Commands
```bash
# Flutter
C:\flutter\bin\flutter.bat pub get
C:\flutter\bin\flutter.bat run -d chrome --web-port=8080
C:\flutter\bin\flutter.bat test test/models/ test/services/
C:\flutter\bin\flutter.bat analyze lib/
C:\flutter\bin\flutter.bat build web

# ML Pipeline
cd D:\SIH\Prototype\Training Ai Model
python scripts/generate_synthetic_data.py
python scripts/train_model.py --epochs_head 10 --epochs_finetune 15
python scripts/export_tflite.py --copy_to_flutter

# Backend
cd D:\SIH\Prototype\CropShield-AI-Docs\CropShield-AI\cropshield-backend
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

---

## Remaining Work

### High Priority
- [ ] **Real datasets** — set up Kaggle credentials, download actual crop disease datasets, retrain model
- [ ] **Android SDK** — install to run on real devices/emulator
- [ ] **Fix remaining warnings** — `withOpacity` → `withValues()`, remove unused imports
- [ ] **TensorBoard** — already installed, run `tensorboard --logdir logs/` during training to visualize

### Medium Priority
- [ ] Battery/storage optimization for background sync
- [ ] Push notifications for nearby outbreak alerts
- [ ] User profile / farm management
- [ ] Add missing `AppTypography` fields: `labelSmall`, `titleSmall`, `headlineSmall`
- [ ] Gallery image picker (currently only camera capture)
- [ ] Flash toggle on camera

### Low Priority
- [ ] Pilot prep with KVKs / FPOs
- [ ] Training material creation
- [ ] App store listing preparation
- [ ] Analytics integration
- [ ] Performance monitoring

### Future Enhancements
- [ ] Satellite imagery integration
- [ ] Community forum / chat
- [ ] Market price integration
- [ ] Multi-day weather forecast
- [ ] Crop calendar / planting reminders
- [ ] Government scheme integration
- [ ] Offline voice packs for key languages (reduce TTS latency)
