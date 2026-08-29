@echo off

:: Start backend in new window
echo Starting Backend Server...
start "CropShield Backend" cmd /k "cd /d D:\SIH\Prototype\CropShield-AI-Docs\CropShield-AI\cropshield-backend && if not exist venv (python -m venv venv) && call venv\Scripts\activate && pip install -r requirements.txt && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000"

:: Wait for backend to start
timeout /t 5 /nobreak >nul

:: Start Flutter app
echo Starting Flutter App...
cd /d "D:\SIH\Prototype\CropShield-AI-EndUser\CropShield-AI\cropshield_ai"
call C:\flutter\bin\flutter.bat run -d chrome --web-port=8080

pause
