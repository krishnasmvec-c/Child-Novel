#!/bin/bash

# Start script for the Speech Practice API backend

echo "Starting Speech Practice API Backend..."

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
fi

# Activate virtual environment
echo "Activating virtual environment..."
source venv/bin/activate

# Install dependencies
echo "Installing dependencies..."
pip install -r requirements.txt

# Check if FFmpeg is installed
if ! command -v ffmpeg &> /dev/null; then
    echo "Warning: FFmpeg not found. Please install FFmpeg for audio processing."
fi

# Create necessary directories
mkdir -p static/audio

# Start the server
echo "Starting server on http://localhost:8000"
python app.py

