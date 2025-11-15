# Firebase Configuration Guide

## Setup Steps

1. **Create Firebase Project**
   - Go to https://console.firebase.google.com
   - Create a new project
   - Enable Google Analytics (optional)

2. **Enable Authentication**
   - Go to Authentication > Sign-in method
   - Enable "Anonymous" authentication

3. **Enable Firestore**
   - Go to Firestore Database
   - Create database in test mode (for development)
   - Set up security rules:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId}/attempts/{attemptId} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
     }
   }
   ```

4. **Add Flutter App to Firebase**
   - Click "Add app" and select Flutter
   - Follow instructions to add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Run `flutterfire configure` if using FlutterFire CLI

5. **Install FlutterFire CLI** (Optional)
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

## File Locations

- Android: `android/app/google-services.json`
- iOS: `ios/Runner/GoogleService-Info.plist`

## Notes

- Never commit `google-services.json` or `GoogleService-Info.plist` to public repositories
- These files are already in `.gitignore`

