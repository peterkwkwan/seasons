import 'package:firebase_core/firebase_core.dart';

/// Client config for Firebase Auth and Cloud Firestore.
///
/// The strings in [options] are placeholders. This file is not a Firebase
/// project, and it does not contain a real apiKey. After the console steps
/// in the repo README, replace apiKey, appId, messagingSenderId, and
/// projectId with the values from google-services.json. Leave the
/// comparison strings in [hasRealProject] as they are.
///
/// google-services.json and a FlutterFire-generated lib/firebase_options.dart
/// are gitignored. Do not commit a real apiKey or a service-account key.
/// The apiKey ships in the APK. The Firestore rules are the lock. There is
/// no anon key and no Storage bucket.
class FirebaseConfig {
  const FirebaseConfig._();

  /// Web OAuth client id (`oauth_client` with `client_type` 3). Not the
  /// Android client id. Passed as `--dart-define` or `dart_defines.json`.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// Replace these four strings only. Leave the same words in [hasRealProject].
  static const FirebaseOptions options = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: '1:000000000000:android:0000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'YOUR_PROJECT_ID',
  );

  static bool get hasRealProject =>
      options.apiKey != 'YOUR_API_KEY' &&
      options.appId != '1:000000000000:android:0000000000000000' &&
      options.messagingSenderId != '000000000000' &&
      options.projectId != 'YOUR_PROJECT_ID';

  static bool get hasGoogleClient {
    final id = googleServerClientId.trim();
    return id.isNotEmpty && !id.startsWith('YOUR_WEB_CLIENT_ID');
  }

  static bool get isConfigured => hasRealProject && hasGoogleClient;

  static const String missingProjectMessage =
      'Sign-in needs a Firebase project. Put the Web client id in '
      'GOOGLE_SERVER_CLIENT_ID, and replace the placeholder apiKey, appId, '
      'messagingSenderId, and projectId in lib/config/firebase_config.dart.';
}
