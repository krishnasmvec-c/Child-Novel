# Project Structure

## 📁 Complete File Structure

```
speech-practice-app/
├── lib/                          # Flutter application code
│   ├── main.dart                # App entry point
│   ├── screens/                 # App screens
│   │   ├── home_page.dart       # Home screen with menu
│   │   ├── practice_page.dart   # Practice session screen
│   │   ├── result_page.dart     # Results display screen
│   │   ├── progress_page.dart   # Progress tracking screen
│   │   └── settings_page.dart   # Settings screen
│   ├── services/                # Business logic services
│   │   ├── api_service.dart     # Backend API integration
│   │   └── firebase_service.dart # Firebase Firestore integration
│   └── widgets/                 # Reusable UI components
│       ├── mic_button.dart      # Microphone recording button
│       ├── score_display.dart   # Accuracy score visualization
│       └── phoneme_list.dart    # Phoneme analysis display
│
├── backend/                     # Python FastAPI backend
│   ├── app.py                   # FastAPI application & routes
│   ├── whisper_model.py        # Whisper STT implementation
│   ├── liess.py                 # LIESS scoring system
│   ├── tts_vits.py              # VITS TTS implementation
│   ├── requirements.txt         # Python dependencies
│   ├── start_server.sh          # Linux/Mac startup script
│   ├── start_server.bat         # Windows startup script
│   ├── utils/                   # Utility modules
│   │   ├── __init__.py
│   │   ├── audio.py             # Audio processing utilities
│   │   └── alignment.py         # Phoneme alignment logic
│   └── static/                  # Static files (generated)
│       └── audio/               # Generated TTS audio files
│
├── assets/                      # Flutter assets
│   ├── images/                  # Word images
│   └── audio/                   # Audio assets
│
├── pubspec.yaml                 # Flutter dependencies
├── README.md                    # Main documentation
├── QUICKSTART.md               # Quick start guide
├── PROJECT_STRUCTURE.md        # This file
├── firebase_config_template.md # Firebase setup guide
└── .gitignore                  # Git ignore rules
```

## 🔑 Key Components

### Frontend (Flutter)
- **5 Screens**: Home, Practice, Results, Progress, Settings
- **2 Services**: API communication, Firebase integration
- **3 Widgets**: Custom UI components
- **Material Design 3**: Modern, kid-friendly UI

### Backend (Python FastAPI)
- **1 Main App**: FastAPI application with CORS
- **3 AI Modules**: Whisper, LIESS, VITS
- **2 Utilities**: Audio processing, Phoneme alignment
- **2 Endpoints**: `/process_audio`, `/tts/{word}`

## 📊 Data Flow

1. **User records audio** → Flutter captures via `record` package
2. **Audio sent to backend** → `/process_audio` endpoint
3. **Backend processes**:
   - Whisper: Speech-to-text
   - Alignment: Phoneme matching
   - LIESS: MFCC scoring
   - VITS: Feedback audio generation
4. **Results returned** → JSON with scores and feedback
5. **Data saved** → Firebase Firestore for progress tracking
6. **UI updates** → Display scores, phonemes, feedback

## 🎯 Features Implemented

✅ Speech-to-Text (Whisper)
✅ Pronunciation Scoring (LIESS)
✅ Text-to-Speech (VITS)
✅ Phoneme Analysis
✅ Progress Tracking
✅ Weekly Charts
✅ Weak Phoneme Detection
✅ Settings (Speed, Voice)
✅ Kid-Friendly UI
✅ Firebase Integration

## 📦 Dependencies

### Flutter
- `record`: Audio recording
- `audioplayers`: Audio playback
- `firebase_core`, `firebase_auth`, `cloud_firestore`: Firebase
- `dio`: HTTP client
- `fl_chart`: Progress charts
- `provider`: State management

### Python
- `fastapi`: Web framework
- `openai-whisper`: Speech recognition
- `librosa`: Audio analysis (MFCC)
- `torch`: Deep learning (for VITS)
- `scikit-learn`: Cosine similarity
- `ffmpeg-python`: Audio conversion

## 🚀 Next Steps for Production

1. **Replace VITS placeholder** with full VITS model
2. **Use espeak-ng** or CMU Pronouncing Dictionary for phonemes
3. **Add authentication** (beyond anonymous)
4. **Implement caching** for TTS audio
5. **Add error recovery** and retry logic
6. **Optimize model loading** (lazy loading)
7. **Add unit tests** for critical components
8. **Set up CI/CD** pipeline
9. **Configure production CORS** properly
10. **Add logging** and monitoring

