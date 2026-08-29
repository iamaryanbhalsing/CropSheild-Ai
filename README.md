# CropShield AI

**SIH 2024 (Team Sudo_Rootkit) — SIH26131**
Farmers-first crop disease detection system. Mobile-first, offline-capable, multilingual (8 Indian languages).

## Overview

CropShield AI helps Indian farmers detect crop diseases instantly using a phone camera and an on-device deep-learning model (MobileNetV2 transfer learning → 2.8 MB quantized TFLite, 36 disease classes across 10 crops). It includes disease remedies, weather-based advisory, an interactive outbreak heatmap, voice guidance (TTS/STT), and full offline support.

## Repository Layout

```
crop_app/    Flutter mobile/web application (Riverpod + Hive + GoRouter + flutter_map)
backend/     FastAPI backend (auth, diagnosis, reports, heatmaps, weather)
training/    ML training pipeline (synthetic data generation, MobileNetV2 training, TFLite export)
docs/        Project documentation (PRD, architecture, design, phases, progress)
scripts/     Convenience batch launchers
```

### Supported Crops (10)
Rice, Wheat, Cotton, Tomato, Potato, Chilli, Sugarcane, Maize, Orange, Pomegranate

### Supported Languages (8)
English, Hindi, Bengali, Telugu, Tamil, Marathi, Gujarati, Kannada — with TTS, STT, and full UI localization.

## Getting Started

### Mobile / Web App (`crop_app/`)
```bash
cd crop_app
flutter pub get
flutter run -d chrome        # web
flutter build web            # production web build
```
Serve the `build/web` output to a phone on the same network:
```bash
python -m http.server 9090 --bind 0.0.0.0
```

### Backend (`backend/`)
```bash
cd backend
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

### Training (`training/`, optional — real model retraining)
```bash
cd training
pip install -r requirements.txt
python scripts/generate_synthetic_data.py
python scripts/train_model.py
python scripts/export_tflite.py
```
The pre-trained quantized TFLite model is already bundled at `crop_app/assets/models/`.

## Tech Stack

- **Flutter** (Dart) + Riverpod, Hive, GoRouter, flutter_map, geolocator
- **TensorFlow** MobileNetV2 transfer learning → TFLite quantization
- **FastAPI** (Python) for backend services
- **Open-Meteo** weather API (free, no key)
- **OpenStreetMap** tiles (free, no key)

## Architecture

See [`docs/Architecture.md`](docs/Architecture.md) and [`docs/PRD.md`](docs/PRD.md).

## Team

Team Sudo_Rootkit — Smart India Hackathon 2024
