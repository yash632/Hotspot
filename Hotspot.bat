@echo off
:: Check for Admin Privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting Administrator privileges...
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
cd /d "%~dp0"

echo Starting Mobile Hotspot without internet...
powershell -ExecutionPolicy Bypass -File "%~dp0StartHotspot.ps1"
if %errorLevel% neq 0 (
    echo [ERROR] Failed to start hotspot.
) else (
    echo [SUCCESS] Hotspot is now running.
)
pause
