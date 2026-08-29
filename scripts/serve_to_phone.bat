@echo off
title CropShield AI - Serve to Phone

REM Get laptop IP
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /i "IPv4" ^| findstr /v "127.0.0.1"') do (
    set "LAPTOP_IP=%%a"
    goto :found
)
:found
set "LAPTOP_IP=%LAPTOP_IP: =%"

echo Your laptop IP: %LAPTOP_IP%
echo.
echo On your phone, open browser and go to:
echo   http://%LAPTOP_IP%:9090
echo.
echo Press Ctrl+C to stop the server.
echo.

cd /d "D:\SIH\Prototype\CropShield-AI-EndUser\CropShield-AI\cropshield_ai\build\web"
python -m http.server 9090 --bind 0.0.0.0
pause
