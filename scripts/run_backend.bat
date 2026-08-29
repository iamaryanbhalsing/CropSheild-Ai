@echo off
title CropShield AI - Backend Server

cd /d "D:\SIH\Prototype\CropShield-AI-Docs\CropShield-AI\cropshield-backend"

if not exist "venv" (
    echo Creating virtual environment...
    python -m venv venv
)

echo Activating virtual environment...
call venv\Scripts\activate

echo Installing dependencies...
pip install -r requirements.txt

echo.
echo Starting FastAPI server at http://localhost:8000
echo API docs at http://localhost:8000/docs
echo.
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
pause
