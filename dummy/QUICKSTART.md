# Quick Start Guide

## 🚀 Getting Started

### 1. Backend Setup (Python)

```bash
# Navigate to backend directory
cd backend

# Create virtual environment (recommended)
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate
# On macOS/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Install FFmpeg (if not already installed)
# Windows: Download from https://ffmpeg.org/download.html
# macOS: brew install ffmpeg
# Linux: sudo apt-get install ffmpeg

# Run the server
python app.py
```

The backend will start on `http://localhost:8000`

### 2. Frontend Setup (Flutter)

```bash
# Install Flutter dependencies
flutter pub get

# For Android: Add google-services.json to android/app/
# For iOS: Add GoogleService-Info.plist to ios/Runner/

# Run the app
flutter run
```

### 3. Firebase Setup

1. Create a Firebase project at https://console.firebase.google.com
2. Enable Anonymous Authentication
3. Create a Firestore database
4. Download configuration files:
   - `google-services.json` for Android → `android/app/`
   - `GoogleService-Info.plist` for iOS → `ios/Runner/`

See `firebase_config_template.md` for detailed instructions.

## 📱 Testing the App

1. **Start Practice**: Tap "Start Practice" on home screen
2. **Listen to Word**: Tap "Listen to Word" button
3. **Record**: Tap and hold the microphone button
4. **View Results**: See your accuracy score and phoneme analysis
5. **Check Progress**: View weekly progress and weak phonemes

## 🔧 Troubleshooting

### Backend Issues

- **FFmpeg not found**: Install FFmpeg and ensure it's in your PATH
- **Port 8000 in use**: Change port in `backend/app.py` (line 134)
- **Whisper model download**: First run will download the model (~500MB)

### Frontend Issues

- **API connection error**: Ensure backend is running on `http://localhost:8000`
- **Firebase errors**: Verify configuration files are in correct locations
- **Audio recording**: Check microphone permissions in device settings

### Common Fixes

- **CORS errors**: Backend CORS is configured for all origins (development only)
- **Audio format issues**: Backend automatically converts audio to WAV format
- **Model loading**: First Whisper transcription may take longer

## 📝 Notes

- The VITS TTS uses a placeholder implementation. For production, integrate a full VITS model.
- Phoneme conversion is simplified. For production, use espeak-ng or CMU Pronouncing Dictionary.
- For mobile testing, update `baseUrl` in `lib/services/api_service.dart` to your backend's IP address.

## 🌐 Network Configuration

For testing on a physical device:

1. Find your computer's IP address:
   - Windows: `ipconfig`
   - macOS/Linux: `ifconfig` or `ip addr`

2. Update `lib/services/api_service.dart`:
   ```dart
   static const String baseUrl = 'http://YOUR_IP_ADDRESS:8000';
   ```

3. Ensure your device and computer are on the same network.

