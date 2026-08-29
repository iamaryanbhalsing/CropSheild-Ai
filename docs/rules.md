# CropShield AI – Development Rules & Guidelines

**Version:** 1.0  
**Date:** August 2026  
**Team:** Sudo_Rootkit

These rules are mandatory for all contributors. They protect farmer safety, offline reliability, model performance, and long-term maintainability.

---

## 1. Core Principles (Non-Negotiable)

1. **Offline-First** – Every core feature (diagnosis, last advisory, voice guidance) must work without internet.
2. **Farmer Safety First** – Never recommend harmful dosages or unproven treatments. Always prefer organic first-line advice and show confidence scores.
3. **Explainability** – AI outputs must be accompanied by confidence and human-readable reasons.
4. **Privacy by Default** – Images stay on device unless user explicitly opts in. Only anonymized metadata is synced.
5. **Accessibility is Core** – Voice + large targets + regional languages are not “nice-to-have”.
6. **Lightweight** – Target mid-range and low-end Android devices (2–4 GB RAM).

---

## 2. What to Use

### Mobile
- **Flutter** + Dart (preferred)
- **TensorFlow Lite** / TFLite Flutter plugin for inference
- **Hive** or **Drift (SQLite)** for local storage
- **Riverpod** or **Bloc** for state management
- **Dio** + connectivity_plus for networking
- **flutter_tts** + speech_to_text (with offline packs where possible)
- **geolocator** (with permission handling)
- **intl** + official Flutter localization for multi-language
- **Sentry** for crash reporting
- **Freezed** + json_serializable for models

### Backend
- **FastAPI** (Python) or NestJS
- **PostgreSQL + PostGIS**
- **Redis**
- **Pydantic** for validation
- **SQLAlchemy** or Prisma
- **Docker**

### ML / Models
- EfficientNet-B0 / MobileNetV3 / custom quantized models
- INT8 quantization mandatory for production models
- Model size target: ≤ 40 MB (prefer ≤ 25 MB)
- Always ship model version + checksum

### Design & Assets
- Material 3 (Flutter) with custom green agricultural theme
- SVG icons where possible
- High-contrast color tokens

---

## 3. What to Avoid

| Avoid | Reason |
|-------|--------|
| Heavy frameworks that bloat APK (unnecessary native modules) | Rural devices have limited storage |
| Pure cloud inference for core diagnosis | Breaks offline promise |
| Unquantized / large models (> 50 MB) | Performance & storage |
| Requiring permanent internet | Violates core product promise |
| Collecting full images by default | Privacy risk |
| LLM-generated medical/chemical advice without guardrails | Safety risk |
| Hard-coded English-only strings | Excludes majority of target users |
| Blocking UI during inference | Bad UX on slow devices |
| Ignoring low-light / blurry image cases | Real field conditions |
| Storing precise GPS without consent | Privacy |

---

## 4. Libraries & Version Policy

- Prefer well-maintained, popular packages with good Android support.
- Pin major versions in `pubspec.yaml` / `requirements.txt`.
- Review new dependencies for:
  - Size impact
  - Offline capability
  - License compatibility
  - Maintenance status
- Never add a dependency solely for convenience if a lighter alternative exists.

---

## 5. Error Handling Rules

### 5.1 Mobile
- Every network call must have a clear offline fallback.
- Camera / inference failures → friendly message + “Try again” + tips (better light, closer leaf, etc.).
- Low confidence (< threshold, e.g. 0.55) → “Uncertain result. Please retake photo or consult local expert.”
- Model load failure → graceful degradation + prompt to re-download when online.
- Never crash the app on missing weather data — fall back to vision-only diagnosis.
- All exceptions must be logged to Sentry (with PII scrubbing).

### 5.2 Backend
- Validate every incoming report (crop, disease enum, lat/lng bounds, timestamp).
- Rate-limit report submissions per device/IP.
- Return meaningful HTTP status codes + error codes that the app can map to user messages.
- Circuit-breaker pattern for external weather APIs.

### 5.3 User-Facing Messages
- Always in the user’s selected language.
- Never show raw stack traces or technical jargon.
- Prefer actionable guidance (“Move closer to the leaf” vs “Inference failed”).

---

## 6. AI / ML Boundaries & Safety

### 6.1 Allowed
- Disease / pest classification from leaf/plant images
- Infected area estimation
- Risk scoring when combined with weather
- Retrieval of pre-approved remedy knowledge base
- Deterministic dosage calculation based on area + crop + chemical label data

### 6.2 Strictly Forbidden
- Generating new chemical formulations or dosages beyond approved knowledge base
- Claiming 100% accuracy
- Medical advice for humans or animals
- Automatic ordering of pesticides without human confirmation
- Using farmer images for any purpose other than diagnosis (unless explicit consent for model improvement)

### 6.3 Mandatory Safeguards
- Always display confidence score
- Always show “This is AI assistance. Confirm with local agri expert / KVK if unsure.”
- Organic remedies listed first
- Dosage calculator must use official label rates + area; never invent numbers
- Model must be versioned; app must refuse to run incompatible model versions
- Confidence threshold below which result is marked “Uncertain”

### 6.4 Model Update Policy
- OTA model updates only over Wi-Fi or when user explicitly allows
- Backward-compatible schema for results
- Checksum verification before loading new model

---

## 7. Code Quality & Process Rules

- All PRs must pass CI (lint + tests + build)
- Minimum test coverage for critical paths: diagnosis flow, dosage calculator, offline sync
- No `print()` in production code — use proper logging
- Feature flags for experimental features (new crops, new models)
- Accessibility labels on all interactive elements
- Support system font scaling
- Dark mode support (optional but recommended for outdoor glare reduction)

---

## 8. Data & Privacy Rules

- Images processed on-device by default
- Only anonymized, grid-level location (not exact GPS) uploaded for heatmaps
- No name, phone, or farm ownership data required for basic use
- Clear in-app privacy explanation in regional language
- User can delete all local history with one action
- Comply with Digital Personal Data Protection Act (India) spirit

---

## 9. Testing Requirements Before Any Release

- [ ] Offline diagnosis works with airplane mode
- [ ] Works on low-end device (≤ 3 GB RAM)
- [ ] Voice guidance plays correctly in at least 3 languages
- [ ] Dosage calculator matches known label rates for 5 crops
- [ ] Low-confidence and error states are handled gracefully
- [ ] Heatmap sync does not block UI
- [ ] Model size and inference time within targets

---

**Enforcement:** Any PR that violates core principles (especially offline-first or safety) will be rejected.

**Questions?** Raise in team channel before implementing workarounds.
