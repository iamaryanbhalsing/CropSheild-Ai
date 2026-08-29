# CropShield AI

**Detect Early. Treat Precisely. Farm Smarter.**

A mobile-first, edge-compatible, zero-connectivity platform that enables Indian farmers to detect crop diseases and pests early, receive precise organic/chemical treatment advice, and contribute to community-level outbreak containment.

## Project Structure

```
CropShield-AI/
├── cropshield_ai/           # Flutter Mobile App
│   ├── lib/
│   │   ├── core/            # Constants, Theme, Utils, Network
│   │   ├── data/            # Models, Repositories, Local DB
│   │   ├── domain/          # Entities, Use Cases
│   │   ├── features/        # Feature modules (Diagnosis, Advisory, etc.)
│   │   ├── services/        # ML, Weather, TTS services
│   │   ├── l10n/            # Localization
│   │   ├── app.dart         # App widget
│   │   └── main.dart        # Entry point
│   └── assets/              # Models, voice packs, images, fonts
│
├── cropshield-backend/      # FastAPI Backend
│   ├── app/
│   │   ├── api/v1/          # API endpoints
│   │   ├── core/            # Config, Security
│   │   ├── models/          # SQLAlchemy models
│   │   ├── services/        # Business logic
│   │   └── main.py          # FastAPI app
│   ├── tests/
│   ├── requirements.txt
│   └── Dockerfile
│
└── docs/                    # Documentation (PRD, Architecture, etc.)
```

## Tech Stack

### Mobile App
- **Framework:** Flutter
- **State Management:** Riverpod
- **Local Storage:** Hive
- **On-device AI:** TensorFlow Lite (Phase 1)
- **Navigation:** GoRouter

### Backend
- **API:** FastAPI
- **Database:** PostgreSQL + PostGIS
- **Cache:** Redis
- **Deployment:** Docker

## Getting Started

### Prerequisites
- Flutter SDK 3.0+
- Python 3.11+
- Docker (optional)

### Mobile App
```bash
cd cropshield_ai
flutter pub get
flutter run
```

### Backend
```bash
cd cropshield-backend
pip install -r requirements.txt
uvicorn app.main:app --reload
```

## Development Phases

- [x] Phase 0: Foundation (Project setup, theme, navigation)
- [ ] Phase 1: Core Offline Diagnosis
- [ ] Phase 2: Advisory & Dosage Calculator
- [ ] Phase 3: Voice & Localization
- [ ] Phase 4: Weather Integration & Early Prediction
- [ ] Phase 5: Community Heatmaps & Backend Sync
- [ ] Phase 6: Polish, Testing & Pilot
- [ ] Phase 7: Scale & Continuous Improvement

## Design System

Based on UI UX Pro Max - Organic Biophilic style with agricultural theme.

**Colors:**
- Primary: `#15803D` (Crop Green)
- Secondary: `#22C55E` (Fresh Sprout)
- Accent: `#A16207` (Wheat Gold)
- Background: `#F0FDF4` (Light Green)

**Typography:**
- Font: Inter (400, 500, 600, 700)

## License

Proprietary - Sudo_Rootkit Team
