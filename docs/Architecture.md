# CropShield AI – System Architecture & Technical Design

**Version:** 1.0  
**Date:** August 2026  
**Team:** Sudo_Rootkit

---

## 1. High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    FARMER DEVICE (Edge)                     │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐   │
│  │ Camera + UI │→ │ TFLite /     │→ │ Advisory Engine  │   │
│  │ (Flutter)   │  │ ONNX Runtime │  │ + Dosage Calc    │   │
│  └─────────────┘  │ (On-device)  │  └──────────────────┘   │
│         │         └──────────────┘           │             │
│         │                │                   │             │
│         ▼                ▼                   ▼             │
│  ┌─────────────────────────────────────────────────────┐   │
│  │           Local SQLite / Hive (Offline Store)       │   │
│  │  • Scans  • History  • Voice packs  • Cached weather│   │
│  └─────────────────────────────────────────────────────┘   │
│                          │ (sync when online)              │
└──────────────────────────┼─────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                     CLOUD LAYER                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │ API Gateway  │→ │ Auth + Sync  │→ │ Aggregation &    │  │
│  │ (FastAPI /   │  │ Service      │  │ Heatmap Service  │  │
│  │  Node)       │  └──────────────┘  └──────────────────┘  │
│  └──────────────┘           │                   │          │
│                             ▼                   ▼          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │ Weather      │  │ Model Update │  │ Authority        │  │
│  │ Proxy / Cache│  │ & OTA        │  │ Dashboard        │  │
│  └──────────────┘  └──────────────┘  └──────────────────┘  │
│                             │                               │
│                             ▼                               │
│                    PostgreSQL + Redis + S3                  │
└─────────────────────────────────────────────────────────────┘
```

**Core Principle:**  
**“AI at the Edge. Intelligence in the Cloud. Protection in the Field.”**

- 100% of diagnosis works offline.
- Cloud is used only for weather enrichment, heatmap aggregation, model updates, and authority views.

---

## 2. Application Flow (Key User Journeys)

### 2.1 Offline Diagnosis Journey (Primary)
1. Farmer opens app → selects crop (or auto-detect)
2. Points camera at leaf/plant → captures image
3. On-device model runs inference (< 8s)
4. Result screen:
   - Disease/Pest name + confidence
   - Infected area estimate
   - Risk level (if weather cached)
   - Top recommended remedies (organic first)
5. Farmer taps “Guidance” → step-by-step + voice playback
6. Optional: mark field size → dosage calculated
7. Result saved locally (geo-tagged if GPS available)

### 2.2 Online Enrichment Journey
1. When connectivity returns → background sync
2. Fetch latest hyper-local weather
3. Re-evaluate risk prediction
4. Upload anonymized report (disease, location grid, timestamp)
5. Download updated model / voice packs if available
6. Show nearby outbreak alerts from heatmap

### 2.3 Authority Journey
1. Login to web dashboard
2. View real-time regional heatmaps
3. Filter by crop / disease / severity
4. Receive early-warning notifications
5. Export reports for KVK action

---

## 3. Recommended Tech Stack

### 3.1 Mobile App (Edge)
| Layer | Technology | Reason |
|-------|------------|--------|
| Framework | **Flutter** (preferred) or React Native | Single codebase, excellent performance, good offline support, strong Android reach |
| On-device AI | **TensorFlow Lite** + TensorFlow Lite Task Library / MediaPipe | Industry standard for mobile CV, quantization, GPU delegate |
| Alternative AI | ONNX Runtime Mobile | If model conversion preferred |
| Local DB | **Hive** or **SQLite (sqflite)** + Drift | Fast, offline-first |
| State Management | Riverpod / Bloc | Predictable, testable |
| Camera | camera + image_picker | |
| Voice | flutter_tts + speech_to_text (with Indic language packs) | |
| Maps / Geo | geolocator + flutter_map (offline tiles optional) | |
| Networking | Dio + connectivity_plus | Graceful offline handling |
| Secure Storage | flutter_secure_storage | |

### 3.2 Backend / Cloud
| Layer | Technology | Reason |
|-------|------------|--------|
| API | **FastAPI** (Python) or NestJS | Fast development, excellent for ML-related services |
| Database | PostgreSQL + PostGIS | Spatial queries for heatmaps |
| Cache / Queue | Redis | Rate limiting, job queues |
| Object Storage | AWS S3 / Cloudflare R2 / MinIO | Model files, optional image samples |
| Auth | Firebase Auth or custom JWT (phone OTP optional) | Low friction |
| Weather | OpenWeatherMap / IMD API / custom proxy with caching | |
| Heatmap | PostGIS + Kepler.gl / Mapbox / Leaflet | |
| Deployment | Docker + Railway / Render / AWS ECS / GCP Cloud Run | |

### 3.3 ML Pipeline (Offline Training)
- Training: PyTorch / TensorFlow
- Models: EfficientNet-B0 / MobileNetV3 / custom lightweight CNN or fused MobileNet + EfficientNet
- Quantization: INT8 / Float16
- Dataset: PlantVillage + Indian crop extensions + on-ground collection
- Active Learning loop for continuous improvement

### 3.4 DevOps & Tooling
- CI/CD: GitHub Actions
- Model versioning: DVC or simple S3 versioning
- Analytics: privacy-first (PostHog self-hosted or Firebase Analytics with care)
- Crash reporting: Sentry (mobile + backend)

---

## 4. Suggested Folder & File Structure

### Mobile App (Flutter)
```
cropshield_ai/
├── android/
├── ios/                          # Future
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── constants/
│   │   ├── theme/
│   │   ├── utils/
│   │   ├── error/
│   │   └── network/
│   ├── data/
│   │   ├── models/
│   │   ├── repositories/
│   │   ├── local/                # Hive / SQLite
│   │   └── remote/               # API clients
│   ├── domain/
│   │   ├── entities/
│   │   └── usecases/
│   ├── features/
│   │   ├── diagnosis/
│   │   │   ├── presentation/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   ├── advisory/
│   │   ├── voice/
│   │   ├── history/
│   │   ├── heatmap/
│   │   └── settings/
│   ├── services/
│   │   ├── ml_service.dart       # TFLite inference
│   │   ├── weather_service.dart
│   │   ├── dosage_calculator.dart
│   │   ├── tts_service.dart
│   │   └── sync_service.dart
│   └── l10n/                     # Localization
├── assets/
│   ├── models/                   # .tflite files
│   ├── voice_packs/
│   ├── images/
│   └── fonts/
├── test/
└── pubspec.yaml
```

### Backend
```
cropshield-backend/
├── app/
│   ├── main.py
│   ├── api/
│   │   ├── v1/
│   │   │   ├── diagnosis.py
│   │   │   ├── reports.py
│   │   │   ├── weather.py
│   │   │   ├── heatmaps.py
│   │   │   └── models.py
│   ├── core/
│   │   ├── config.py
│   │   ├── security.py
│   │   └── database.py
│   ├── models/                   # SQLAlchemy / Pydantic
│   ├── services/
│   │   ├── aggregation.py
│   │   ├── weather_proxy.py
│   │   └── model_ota.py
│   └── utils/
├── tests/
├── Dockerfile
└── requirements.txt
```

---

## 5. Data Flow Summary

1. **Capture** → Image → Preprocess (resize, normalize) → TFLite inference → Result object
2. **Enrich** (if online) → Weather API → Risk score update
3. **Advise** → Rule engine / knowledge base + dosage formula → Guidance text + audio
4. **Store** → Local DB + optional geo-tag
5. **Sync** → Anonymized report → Backend → Heatmap aggregation → Authority view

---

## 6. Key Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Mobile framework | Flutter | Best offline + performance + single codebase for Android-first India |
| On-device runtime | TFLite | Mature, quantized models, GPU/NNAPI support |
| Offline strategy | Local-first with eventual consistency | Rural connectivity reality |
| Privacy default | On-device processing | Builds farmer trust |
| Dosage logic | Deterministic calculator (not pure LLM) | Safety & explainability |
| Voice | On-device TTS packs + cloud fallback | Works offline |

---

**Next Document:** `rules.md` (coding standards, AI boundaries, libraries)
