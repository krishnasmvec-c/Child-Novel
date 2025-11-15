@echo off
REM Start script for the Speech Practice API backend (Windows)

echo Starting Speech Practice API Backend...

REM Check if virtual environment exists
if not exist "venv" (
    echo Creating virtual environment...
    python -m venv venv
)

REM Activate virtual environment
echo Activating virtual environment...
call venv\Scripts\activate.bat

REM Install dependencies
echo Installing dependencies...
pip install -r requirements.txt

REM Check if FFmpeg is installed
where ffmpeg >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo Warning: FFmpeg not found. Please install FFmpeg for audio processing.
)

REM Create necessary directories
if not exist "static\audio" mkdir static\audio

REM Start the server
echo Starting server on http://localhost:8000
python app.py

pause

