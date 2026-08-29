# CropShield AI – Product Requirements Document (PRD)

**Version:** 1.0  
**Date:** August 2026  
**Team:** Sudo_Rootkit  
**Problem Statement ID:** SIH26131  
**Category:** Software  
**Tagline:** Detect Early. Treat Precisely. Farm Smarter.

---

## 1. Overview

### 1.1 Product Vision
CropShield AI is a **mobile-first, edge-compatible, zero-connectivity** platform that enables Indian farmers — especially smallholders, low-literacy, and elderly users — to detect crop diseases and pests early, receive precise organic/chemical treatment advice, and contribute to community-level outbreak containment.

### 1.2 Problem Statement
Farmers lose 30–40% of yield due to late detection of diseases/pests. Key barriers:
- Lack of internet connectivity in rural areas
- Language and literacy barriers
- Over-application of pesticides (cost + soil damage)
- No early-warning system before visible symptoms
- Fragmented data for agricultural authorities (KVKs)

### 1.3 Solution Summary
A smartphone app that:
1. Runs lightweight Computer Vision models **offline** on basic Android devices.
2. Combines image scan + hyper-local weather (temperature, humidity, soil moisture) for **pre-symptomatic prediction**.
3. Calculates exact dosage based on infected area / field size.
4. Provides step-by-step guidance in regional languages via **text + voice**.
5. Aggregates anonymized geo-tagged reports into regional heatmaps for authorities.

---

## 2. Target Users

| Persona | Description | Primary Needs |
|---------|-------------|---------------|
| **Primary: Smallholder Farmer** | 0.5–5 acre land, limited literacy, basic smartphone (Android 8+), intermittent 4G | Offline scan, voice guidance, cheap/precise remedies |
| **Secondary: Elderly / Low-literacy Farmer** | Cannot read or type easily | Voice-first interface, large buttons, regional dialects |
| **Tertiary: Progressive Farmer / FPO member** | Wants data history and community insights | Historical records, crop rotation advice, heatmaps |
| **Authority User** | KVK officer, Agri Dept, progressive FPO | Regional outbreak heatmaps, early warning dashboard |

---

## 3. Goals & Success Metrics

### 3.1 Business / Impact Goals
- Reduce crop loss by **30–40%** through early detection
- Cut unnecessary chemical expenditure via precise dosing
- Increase adoption among low-literacy users via voice + regional language
- Enable KVKs to contain outbreaks earlier

### 3.2 Product Metrics (MVP → Scale)
| Metric | Target (6 months) |
|--------|-------------------|
| Offline diagnosis success rate | ≥ 85% on basic devices |
| Time to diagnosis (offline) | < 8 seconds |
| Voice guidance usage | ≥ 60% of sessions |
| User retention (30-day) | ≥ 40% |
| Heatmap reports submitted | ≥ 5,000 / month (pilot region) |

---

## 4. Functional Requirements

### 4.1 Core Diagnosis Engine
- Real-time camera capture of leaf / plant
- On-device image classification & detection (diseases + pests)
- Infected area size estimation
- Confidence score display
- Multi-crop support (start with top 8–10 Indian crops: rice, wheat, cotton, tomato, potato, chilli, sugarcane, maize, etc.)

### 4.2 Multi-modal Early Prediction
- When online (or cached): fetch hyper-local weather (temp, humidity)
- Optional soil moisture input (manual or sensor later)
- Combine vision result + weather to predict outbreak risk **before visible symptoms**
- Risk level: Low / Medium / High with explanation

### 4.3 Precision Advisory & Dosage Calculator
- Recommend organic remedies first, then chemical
- Calculate exact dosage based on:
  - Detected infected area
  - User-entered field size (or auto-estimate)
  - Crop type
- Step-by-step application instructions
- Preventive care tips

### 4.4 Accessibility Layer
- Full regional language support (Hindi + major state languages / dialects)
- Text-to-Speech (TTS) for all guidance
- Speech-to-Text (STT) for input where possible
- Large touch targets, high contrast, minimal text density
- Offline voice packs for key languages

### 4.5 Community & Mapping
- Geo-tagged, anonymized disease/pest reports
- Automatic aggregation into regional heatmaps
- Farmer view: nearby outbreak alerts
- Authority dashboard: real-time heatmaps + early warning

### 4.6 Data & History
- Per-plot historical crop health records
- Insights for crop rotation and long-term land management
- Offline-first storage with background sync when connectivity returns

### 4.7 Edge + Cloud Architecture Support
- All diagnosis works 100% offline
- Weather, heatmap sync, model updates happen when online
- Lightweight model download / OTA update mechanism

---

## 5. Non-Functional Requirements

| Category | Requirement |
|----------|-------------|
| **Performance** | Diagnosis < 8s on mid-range Android (4GB RAM) |
| **Offline** | Full diagnosis + last advisory + voice work without internet |
| **Device Support** | Android 8.0+ (target 90%+ of rural smartphones) |
| **Model Size** | On-device model ≤ 25–40 MB |
| **Battery** | Minimal continuous camera use; efficient inference |
| **Privacy** | Images processed on-device by default; only anonymized metadata uploaded |
| **Accessibility** | WCAG 2.1 AA inspired + voice-first + large fonts |
| **Localization** | Minimum 8 Indian languages at launch |
| **Security** | No PII required; optional phone for sync only |
| **Scalability** | Backend must handle 100k+ concurrent reports in pilot states |

---

## 6. Out of Scope (v1)
- Hardware sensors / IoT devices (future phase)
- Automatic pesticide spraying robots
- Full e-commerce for pesticide purchase
- iOS support in MVP (Android first)
- Real-time video diagnosis (still images only)

---

## 7. Assumptions & Dependencies
- Farmers own or can access a basic Android smartphone
- Open weather APIs available (or offline cache strategy)
- Public / open datasets exist for training (PlantVillage + Indian extensions)
- Regional TTS/STT engines available (Indic languages)
- KVK / Agri Dept willingness to consume heatmaps

---

## 8. Risks & Mitigations
| Risk | Mitigation |
|------|------------|
| Model accuracy drops in real field conditions | Continuous on-ground data collection + active learning loop |
| Low-end device performance | Aggressive model quantization + testing on 2–3 GB RAM devices |
| Language coverage gaps | Prioritize top 8 languages; community contribution later |
| Farmer trust | Clear confidence scores + “consult local expert” fallback |
| Data privacy concerns | On-device processing default + transparent privacy policy |

---

**Document Owner:** Sudo_Rootkit  
**Status:** Ready for development kickoff
