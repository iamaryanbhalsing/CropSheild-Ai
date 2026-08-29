@echo off
echo ============================================================
echo CropShield AI - Full Training Pipeline
echo ============================================================
echo.

REM Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python not found. Install Python 3.9+ first.
    pause
    exit /b 1
)

REM Check TensorFlow
python -c "import tensorflow; print(f'TensorFlow {tensorflow.__version__}')" 2>nul
if errorlevel 1 (
    echo TensorFlow not found. Installing requirements...
    pip install -r requirements.txt
)

echo.
echo Step 1: Download and merge datasets
echo ============================================================
python scripts/download_dataset.py

echo.
echo Step 2: Train model
echo ============================================================
python scripts/train_model.py --epochs_head 10 --epochs_finetune 15 --batch_size 32

echo.
echo Step 3: Export to TFLite
echo ============================================================
python scripts/export_tflite.py --copy_to_flutter

echo.
echo ============================================================
echo PIPELINE COMPLETE
echo ============================================================
echo Output files in: output\
echo Flutter assets copied to: ..\CropShield-AI-EndUser\CropShield-AI\cropshield_ai\assets\models\
echo.

echo Launching Flutter app on Chrome...
cd /d "%~dp0..\CropShield-AI-EndUser\CropShield-AI\cropshield_ai"
call "C:\flutter\bin\flutter.bat" run -d chrome --no-pub

pause
