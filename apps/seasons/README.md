# Seasons patient app

Android diary. Application id `com.seasons.seasons_app` (not registered on Play).

Firebase Authentication (Google) and Cloud Firestore on the Spark plan. No Storage, no Cloud Functions, no Blaze plan. This folder does not contain a Firebase project.

How to run, and what still has to be pasted into the Firebase console, is in the [root README](../../README.md). Rules: [`firestore.rules`](../../firestore.rules). Collections and the `clinics/AMBER` document: [`firestore/collections.md`](../../firestore/collections.md). Value-by-value setup: [`docs/firebase-setup.md`](../../docs/firebase-setup.md).

```bash
flutter pub get
cp dart_defines.example.json dart_defines.json
flutter run --dart-define-from-file=dart_defines.json
```

`dart_defines.json` is the Web client id only (`GOOGLE_SERVER_CLIENT_ID`). `android/app/google-services.json` and `lib/firebase_options.dart` stay off git. Replace the placeholder `apiKey`, `appId`, `messagingSenderId`, and `projectId` in `lib/config/firebase_config.dart` from that json, and do not commit the real values. There is no anon key.
