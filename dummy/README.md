# Child Speech Practice & Pronunciation Improvement App

A complete end-to-end Flutter + Python FastAPI application for helping children improve their speech and pronunciation using AI-powered analysis.

## 🎯 Features

- **Speech Recognition**: Uses OpenAI Whisper for accurate speech-to-text conversion
- **Pronunciation Scoring**: LIESS (Linguistic Integrated Error Scoring System) using MFCC features and cosine similarity
- **Text-to-Speech**: VITS-based TTS for child-friendly voice feedback
- **Progress Tracking**: Firebase Firestore integration for tracking practice attempts
- **Visual Feedback**: Phoneme-level analysis and accuracy visualization
- **Kid-Friendly UI**: Colorful, intuitive interface designed for children

## 🏗️ Architecture

### Frontend (Flutter)
- **Screens**: Home, Practice, Results, Progress, Settings
- **Services**: API integration, Firebase services
- **Widgets**: Custom UI components for mic button, score display, phoneme analysis

### Backend (Python FastAPI)
- **Whisper STT**: Speech-to-text conversion
- **LIESS Scoring**: MFCC-based pronunciation analysis
- **VITS TTS**: Text-to-speech synthesis
- **Audio Processing**: Format conversion and preprocessing utilities

## 📦 Installation

### Prerequisites
- Flutter SDK (3.0+)
- Python 3.8+
- Firebase project setup
- FFmpeg installed on system

### Backend Setup

```bash
cd backend
pip install -r requirements.txt
python app.py
```

The API will run on `http://localhost:8000`

### Frontend Setup

```bash
flutter pub get
flutter run
```

### Firebase Configuration

1. Create a Firebase project
2. Enable Authentication (Anonymous)
3. Enable Firestore Database
4. Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) to your Flutter project
5. Update Firebase initialization in `lib/main.dart` if needed

## 🚀 Usage

1. **Start Practice**: Tap "Start Practice" on the home screen
2. **Listen**: Tap "Listen to Word" to hear the correct pronunciation
3. **Record**: Tap and hold the microphone button to record your pronunciation
4. **Review**: View your accuracy score, phoneme analysis, and feedback
5. **Track Progress**: Check your weekly progress and weak phonemes

## 📁 Project Structure

```
.
├── lib/
│   ├── screens/
│   │   ├── home_page.dart
│   │   ├── practice_page.dart
│   │   ├── result_page.dart
│   │   ├── progress_page.dart
│   │   └── settings_page.dart
│   ├── services/
│   │   ├── api_service.dart
│   │   └── firebase_service.dart
│   ├── widgets/
│   │   ├── mic_button.dart
│   │   ├── score_display.dart
│   │   └── phoneme_list.dart
│   └── main.dart
├── backend/
│   ├── app.py
│   ├── whisper_model.py
│   ├── liess.py
│   ├── tts_vits.py
│   ├── utils/
│   │   ├── audio.py
│   │   └── alignment.py
│   └── requirements.txt
└── pubspec.yaml
```

## 🔧 Configuration

### API Endpoint
Update the base URL in `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'http://your-backend-url:8000';
```

### Voice Settings
Adjust voice parameters in `lib/screens/settings_page.dart` and `backend/tts_vits.py`

## 📝 Notes

- The VITS TTS implementation includes a placeholder for demo purposes. In production, integrate a full VITS model.
- Phoneme conversion uses simplified mapping. For production, use espeak-ng or CMU Pronouncing Dictionary.
- Ensure FFmpeg is installed for audio format conversion.

## 🐛 Troubleshooting

- **Audio recording issues**: Check microphone permissions in device settings
- **API connection errors**: Verify backend is running and CORS is configured
- **Firebase errors**: Ensure Firebase configuration files are properly added

## 📄 License

This project is provided as-is for educational and development purposes.

