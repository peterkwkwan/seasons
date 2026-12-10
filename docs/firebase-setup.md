# Firebase setup for the seasons diary

This file does not create a Firebase project. The console work below is what Peter pastes and clicks. The app stays on the **Spark** plan: Firebase Authentication (Google) and Cloud Firestore. No Storage, no Cloud Functions, no Blaze plan, no service-account key, no web app.

Package name: `com.seasons.seasons_app`. Do not register `com.femm.femm_app`.

Do not reuse the old Web client `497406004004-vucsq218h9lhhvep09ls25o9i13vq36i.apps.googleusercontent.com` or the old host `puopkxhzijhzcaqpqqns.supabase.co`.

## Console

1. Firebase console → Add project. Name it `seasons`. Skip Analytics. Stay on **Spark**. Decline the billing account when the console offers it. Do not enable Storage.
2. Add an Android app. Package name `com.seasons.seasons_app`. Add the debug SHA-1 and SHA-256. Download `google-services.json`.
3. Authentication → Sign-in method → Google → Enable. Set the support email. Copy the **Web** client id.
4. On the Google Cloud project Firebase creates, open the OAuth consent screen. App name Seasons, support email, **Testing**, and the Google accounts that will sign in. Scopes: `openid`, email, profile. A release SHA-1 waits until Play, which this prototype does not do.
5. Firestore → Create database → production mode → region `asia-east2` (Hong Kong). If that region is not offered, `asia-southeast1` (Singapore). Native mode, default database. The region cannot be changed later.
6. Rules → paste [`firestore.rules`](../firestore.rules) → Publish. Do this before any client is pointed at the project.
7. Data → add document id `AMBER` in collection `clinics`. Fields: `code` `AMBER` (string), `name` `Amber Health` (string), `region` `Hong Kong` (string), `created_at` (timestamp). Do not create patient documents by hand.
8. Stop. Do not open Storage. Do not enable Cloud Functions. Do not add a web app. Do not download a service-account key.

Debug keystore:

```bash
keytool -list -v \
  -alias androiddebugkey \
  -keystore ~/.android/debug.keystore \
  -storepass android -keypass android
```

Let Firebase create the OAuth clients from the package and those fingerprints. If `oauth_client` in `google-services.json` is empty, the SHA-1 was missing when the file was downloaded. Add the fingerprints and download the file again.

## Where each value goes

`google-services.json` is saved at `apps/seasons/android/app/google-services.json`. It is gitignored. The Android Gradle plugin applies only when that file is present.

`apps/seasons/lib/config/firebase_config.dart` is committed with placeholders so the app analyzes before a project exists. Replace these four strings and do not commit the result:

| `google-services.json` | `FirebaseOptions` in `firebase_config.dart` |
| --- | --- |
| `client[0].api_key[0].current_key` | `apiKey` |
| `client[0].client_info.mobilesdk_app_id` | `appId` |
| `project_info.project_number` | `messagingSenderId` |
| `project_info.project_id` | `projectId` |

Leave the `YOUR_API_KEY`, `YOUR_PROJECT_ID`, `000000000000`, and `1:000000000000:android:0000000000000000` comparisons in `hasRealProject` as written. Those strings are how the app tells a filled-in file from the placeholder. Do not set `storageBucket`.

`GOOGLE_SERVER_CLIENT_ID` is the Web client id: the `oauth_client` entry whose `client_type` is `3`, also shown on the Google provider page. Put it in `apps/seasons/dart_defines.json` (copy from `dart_defines.example.json`). It is not the Android client id.

```bash
cd apps/seasons
cp dart_defines.example.json dart_defines.json
flutter run --dart-define-from-file=dart_defines.json
```

`google_sign_in` 7 calls `initialize(serverClientId:)` and then `authenticate()`. The app exchanges the ID token with `FirebaseAuth.signInWithCredential(GoogleAuthProvider.credential(idToken:))`. There is no nonce checkbox and no `https://….supabase.co/auth/v1/callback`.

A FlutterFire `lib/firebase_options.dart` is gitignored if you generate one. The app reads `lib/config/firebase_config.dart`, not that generated file. Copy the four fields across. Do not commit either real file.

The apiKey is a client identifier. It ships in the APK. [`firestore.rules`](../firestore.rules) is what locks the data. A service-account private key bypasses the rules. It does not go in the app, the portal, git, or GitHub Actions.

## What the rules already enforce

Signed-out access is denied. Another uid cannot read her profile, enrollment, or days. Listing `clinics` is denied. `clinics/AMBER` can be read by a signed-in patient. A check-in whose id is not today in Hong Kong is denied, including an update of an earlier day. A missing or unknown score is denied. An enrollment can be created only on her own uid, only as `active`, and only when that clinic document already exists. Delete is denied. Unlisted paths are denied.

The phone also refuses a check-in that is not today. The rules use `request.time` plus 8 hours, which is the Asia/Hong_Kong date. Hong Kong has no daylight saving.

Collection fields: [`firestore/collections.md`](../firestore/collections.md).
