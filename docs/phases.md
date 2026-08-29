# CropShield AI – Development Phases

**Version:** 1.0  
**Date:** August 2026  
**Team:** Sudo_Rootkit  
**Approach:** Build incrementally. Each phase must be demoable and usable offline where applicable.

---

## Phase Overview

| Phase | Name | Duration (Ideal) | Goal | Key Deliverable |
|-------|------|------------------|------|-----------------|
| 0 | Foundation | 1 week | Project setup & architecture | Repo + CI + basic shell |
| 1 | Core Offline Diagnosis | 3–4 weeks | Working edge AI scanner | Camera → Result screen offline |
| 2 | Advisory & Dosage | 2 weeks | Actionable treatment advice | Remedy + dosage calculator |
| 3 | Voice & Localization | 2–3 weeks | Accessibility for low-literacy | Full voice guidance + 5+ languages |
| 4 | Weather & Early Prediction | 2 weeks | Pre-symptomatic risk | Multi-modal prediction |
| 5 | Community Heatmaps & Sync | 3 weeks | Backend + authority view | Regional heatmaps live |
| 6 | Polish, Testing & Pilot | 2–3 weeks | Production readiness | On-ground pilot ready |
| 7 | Scale & Continuous Improvement | Ongoing | More crops, better models | Continuous learning loop |

**Total to Pilot-Ready:** ~14–17 weeks (aggressive but achievable with focused team)

---

## Phase 0 – Foundation (Week 1)

**Objective:** Clean, scalable project skeleton that follows Architecture.md and rules.md.

**Tasks:**
- Initialize Flutter (or chosen) project with proper folder structure
- Set up CI (lint, test, build APK)
- Define theme tokens (see design.md)
- Implement basic navigation shell + offline-first local DB
- Add connectivity monitoring
- Create empty ML service interface
- Backend skeleton (FastAPI/Nest) with health check
- Documentation (this set of .md files) in repo

**Exit Criteria:**
- App launches on Android emulator/device
- Can switch languages (placeholder)
- Local DB read/write works
- CI green

---

## Phase 1 – Core Offline Diagnosis (Weeks 2–5)

**Objective:** Farmer can open app, take photo of leaf, and get disease/pest name + confidence **completely offline**.

**Tasks:**
- Integrate camera
- Image preprocessing pipeline
- Load & run quantized TFLite model (start with 3–5 major crops)
- Result screen (name, confidence, infected area estimate if possible)
- Save scan history locally
- Handle low-confidence / error states gracefully
- Basic crop selector
- Performance optimization (inference < 8s on mid-range device)

**Exit Criteria:**
- Airplane mode → full diagnosis works
- Works on 3 GB RAM device
- At least 3 crops with acceptable accuracy on test set
- Clear “Uncertain – retake photo” flow

**Demo Script:** Open app → Select crop → Capture → See result offline.

---

## Phase 2 – Advisory & Dosage Calculator (Weeks 6–7)

**Objective:** After diagnosis, farmer receives precise, actionable treatment advice.

**Tasks:**
- Knowledge base of organic + chemical remedies (structured JSON / local DB)
- Dosage calculator (infected area or field size × recommended rate)
- Step-by-step application instructions
- “Organic first” prioritization
- Preventive care tips
- Save preferred remedies in history

**Exit Criteria:**
- For every supported disease, at least one organic and one chemical recommendation exists
- Dosage numbers are deterministic and match known label rates
- User can enter field size and get exact amount

**Demo Script:** Diagnose → See organic recommendation first → Enter 1 acre → See exact dosage.

---

## Phase 3 – Voice & Localization (Weeks 8–10)

**Objective:** App becomes usable by low-literacy and elderly farmers.

**Tasks:**
- Full localization infrastructure (Hindi + 4–7 more major languages)
- On-device / offline TTS for all guidance screens
- Large touch targets, high contrast, simplified UI flows
- Speech-to-text for crop selection / basic commands (where reliable)
- Voice packs downloadable when online
- Accessibility testing with real low-literacy users if possible

**Exit Criteria:**
- Complete flow (scan → result → guidance) works with voice only in Hindi + 2 other languages
- No critical text is English-only
- Font scaling and large buttons verified

**Demo Script:** Switch to Hindi → Diagnose → Play full voice guidance without reading screen.

---

## Phase 4 – Weather Integration & Early Prediction (Weeks 11–12)

**Objective:** Move from reactive detection to proactive risk prediction.

**Tasks:**
- Weather service (proxy + caching)
- Combine vision result + temperature + humidity (soil moisture optional/manual)
- Risk level (Low/Medium/High) with explanation
- Offline fallback (use last cached weather or vision-only)
- Alert when risk is high even if symptoms mild

**Exit Criteria:**
- When online, risk score appears after diagnosis
- When offline, graceful degradation
- Clear explanation of why risk is elevated

**Demo Script:** Diagnose healthy-looking leaf + high humidity → “Elevated fungal risk – monitor closely”.

---

## Phase 5 – Community Heatmaps & Backend Sync (Weeks 13–15)

**Objective:** Individual scans become collective early-warning system.

**Tasks:**
- Anonymized report submission (disease, crop, coarse geo, timestamp, severity)
- Backend aggregation service + PostGIS
- Farmer-side: nearby outbreak alerts
- Authority web dashboard (simple heatmap + filters)
- Background sync when connectivity returns
- Model OTA update mechanism
- Privacy controls and consent

**Exit Criteria:**
- Reports appear on heatmap within minutes of sync
- Authority can filter by crop/disease/region
- Farmer sees “Nearby alert” when relevant
- Sync never blocks diagnosis UI

**Demo Script:** Two devices in same region report same disease → Heatmap updates → Third device sees alert.

---

## Phase 6 – Polish, Testing & On-Ground Pilot (Weeks 16–18)

**Objective:** Production-ready, trustworthy, pilot-ready product.

**Tasks:**
- End-to-end testing on low-end devices
- Real field image collection & model fine-tuning
- UX polish (loading states, empty states, error messages)
- Privacy policy + in-app explanation in regional languages
- Battery & storage optimization
- Crash-free sessions target > 99%
- Prepare pilot with 1–2 KVKs / FPOs
- Training material for farmers (voice + short video)

**Exit Criteria:**
- Passes all rules.md testing checklist
- Successful pilot with real farmers (feedback collected)
- Model accuracy validated on local crop varieties
- Ready for SIH final demo + limited public pilot

---

## Phase 7 – Continuous Improvement (Post-Pilot)

- Expand crop coverage
- Active learning pipeline (opt-in image contribution)
- Better soil moisture integration (future sensors)
- iOS version
- Deeper KVK / government dashboard features
- Partnerships for remedy supply chain (optional)

---

## Phase Dependencies & Parallel Work

- ML model training can run in parallel from Phase 1 onward
- Backend can start in Phase 0/1 and mature by Phase 5
- Localization strings can be prepared early (Phase 1–2)
- Design system (design.md) must be locked by end of Phase 0

---

## Definition of Done (Every Phase)

- Feature works offline where required
- Follows rules.md (especially safety & privacy)
- Documented in code + updated architecture if needed
- Demoable to non-technical stakeholders
- Tested on at least one mid-range and one low-end Android device

---

**Team Recommendation:** Assign one person as “Offline Guardian” and one as “Safety Guardian” for every PR review.
