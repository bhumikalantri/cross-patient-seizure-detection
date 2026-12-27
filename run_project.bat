@echo off
setlocal enabledelayedexpansion

title Cross-Patient EEG Seizure Detection & Domain Adaptation Server

:: Ensure execution from this exact directory
cd /d "%~dp0"

echo ===============================================================================
echo   CROSS-PATIENT SEIZURE DETECTION USING DOMAIN ADAPTATION
echo   Startup Script -- Final Year Engineering Deliverable
echo ===============================================================================
echo.
echo [*] Working Directory: %CD%

:: 1. Check Python Availability
where python >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Python is not found in your system PATH.
    echo Please install Python 3.10+ or activate your virtual environment.
    echo Example: py -3 -m venv venv ^&^& venv\Scripts\activate
    pause
    exit /b 1
)

for /f "tokens=*" %%i in ('python --version 2^>^&1') do set PY_VER=%%i
echo [*] Detected: %PY_VER%

:: 2. Verify Core Dependencies
echo [*] Verifying essential packages...
python -c "import torch, numpy, scipy, sklearn, pandas, fastapi, uvicorn; print('[OK] All required packages verified.')" 2>nul
if %ERRORLEVEL% neq 0 (
    echo.
    echo [WARNING] One or more core dependencies are missing in the active environment.
    echo To install all required dependencies, run:
    echo     pip install -r requirements.txt
    echo.
    set /p INSTALL_DEP="Would you like to run 'pip install -r requirements.txt' now? (Y/N): "
    if /i "!INSTALL_DEP!"=="Y" (
        pip install -r requirements.txt
    ) else (
        echo Startup aborted. Please install dependencies and rerun.
        pause
        exit /b 1
    )
)

:: 3. Launch Backend & Frontend Server
echo.
echo ===============================================================================
echo   Starting EEG Analysis Server at http://127.0.0.1:8000
echo   Press Ctrl+C to terminate the server.
echo ===============================================================================
echo.

:: Automatically open browser after 2 seconds in background
start "" cmd /c "timeout /t 2 /nobreak >nul & start http://127.0.0.1:8000"

:: Start Uvicorn Server directly hosting both API and frontend
python -m uvicorn backend.app:app --host 127.0.0.1 --port 8000 --reload-dir backend

pause
