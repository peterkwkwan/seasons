# seasons

Hong Kong menopause follow-up. The patient keeps one diary. The clinic pays; she does not, and no price is shown. English UI. A calendar day is a day in Asia/Hong_Kong.

`AMBER` confirms Amber Health. While that enrollment is active, Amber Health can see her name and her recent check-ins. If she leaves, or the clinic cancels, she keeps the diary. This prototype has no screen that ends an enrollment, no clinic dashboard, and no staff login.

Symptom tracking, not a diagnosis.

The patient diary uses **Firebase Authentication (Google)** and **Cloud Firestore** on the **Spark** plan. No Storage, no Cloud Functions, and no Blaze plan. The PDF is built on the phone and is not uploaded. This checkout does not include a Firebase project. The machine that made this change did not create one in the console.

## Repo layout

| Path | Role |
| --- | --- |
| `apps/seasons` | Flutter Android patient app (`com.seasons.seasons_app`, not registered) |
| `apps/portal` | Vite clinic-nav demo. Screens and the `localStorage` demo are unchanged. No Firebase app. |
| `firestore.rules` | Security rules. Paste this file in the Firestore console before pointing the app at the project. |
| `firestore/collections.md` | The four collections, and the `clinics/AMBER` document to create by hand. |
| `docs/firebase-setup.md` | The same console steps, plus which value goes in which local file. |
| `docs/` | Older clinic-nav notes. They are not this diary. Do not apply them here. |

## Run the patient app

Flutter 3.35+ (this tree was analyzed on Flutter 3.50 / Dart 3.14). Android SDK for a device or emulator.

```bash
cd apps/seasons
flutter pub get
cp dart_defines.example.json dart_defines.json
flutter run --dart-define-from-file=dart_defines.json
```

Or pass the Web client id directly:

```bash
cd apps/seasons
flutter run \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

Without a real project the app still opens. **Continue with Google** stays on the welcome screen and says what is missing. `dart_defines.json`, `android/app/google-services.json`, and `lib/firebase_options.dart` are gitignored. Do not commit them. Do not commit a service-account key. There is no anon key. The apiKey in the client config ships in the APK. The rules are the lock.

The placeholders in `apps/seasons/lib/config/firebase_config.dart` are not a project. Replace `apiKey`, `appId`, `messagingSenderId`, and `projectId` locally after you download `google-services.json`. Leave the `YOUR_*` strings inside `hasRealProject` unchanged, or the app will still treat the file as empty. Do not commit the real values.

## What Peter pastes in the Firebase console

Do this in the console. This repo cannot do it.

1. Firebase console → Add project. Name it `seasons`. Skip Analytics. Stay on **Spark**. Do not upgrade to Blaze. Do not enable Storage.
2. Add an Android app. Package name `com.seasons.seasons_app`. Add the debug SHA-1 and SHA-256 from the command below. Download `google-services.json` into `apps/seasons/android/app/google-services.json` (gitignored). If `oauth_client` is empty, the fingerprints were late: add them and download the file again.
3. Authentication → Sign-in method → Google → Enable. Set the support email. Copy the **Web** client id into `GOOGLE_SERVER_CLIENT_ID` in `apps/seasons/dart_defines.json`. That id is `oauth_client` with `client_type` 3. It is not the Android client id.
4. On that same Google Cloud project, set the OAuth consent screen to Testing, app name Seasons, and add the Google accounts that will sign in. Scopes: `openid`, email, profile.
5. Firestore → Create database → production mode → region `asia-east2` (Hong Kong). If that region is not offered, `asia-southeast1` (Singapore). Region cannot be changed later. Native mode, default database.
6. Rules → paste [`firestore.rules`](./firestore.rules) → Publish.
7. Data → add document `clinics/AMBER` with `code` `AMBER`, `name` `Amber Health`, `region` `Hong Kong`, and `created_at` (timestamp). Do not create patient documents by hand. Clients cannot create the clinic document. The console write bypasses the rules.
8. Stop. Do not open Storage. Do not enable Cloud Functions. Do not add a web app. Do not download a service-account key. Do not register `com.femm.femm_app`. Do not reuse the old Web client `497406004004-vucsq218h9lhhvep09ls25o9i13vq36i.apps.googleusercontent.com` or the old host `puopkxhzijhzcaqpqqns.supabase.co`.

Debug fingerprints:

```bash
keytool -list -v \
  -alias androiddebugkey \
  -keystore ~/.android/debug.keystore \
  -storepass android -keypass android
```

From `google-services.json`, paste these into `lib/config/firebase_config.dart`:

| `google-services.json` | `FirebaseOptions` |
| --- | --- |
| `client[0].api_key[0].current_key` | `apiKey` |
| `client[0].client_info.mobilesdk_app_id` | `appId` |
| `project_info.project_number` | `messagingSenderId` |
| `project_info.project_id` | `projectId` |

Do not set a Storage bucket. The Gradle plugin applies itself when `google-services.json` is present.

Field-by-field notes: [`docs/firebase-setup.md`](./docs/firebase-setup.md) and [`firestore/collections.md`](./firestore/collections.md).

## What the app does once that is in place

Continue with Google, then the clinic code. `AMBER` in any letter case confirms Amber Health. A blank code stays on that screen (“Enter the code from your clinic.”). Any other code stays there (“That code does not match a clinic.”). Join opens Today. A later launch with an active enrollment opens Today.

One check-in per Hong Kong day. She can change today’s six scores, overall feeling, period, and note until that date ends. Overall feeling is optional: Rough, Low, Okay, Good, or Great. Leaving it unset stores null. Earlier days stay as saved. The rules reject any other date, using `request.time` plus 8 hours, not the phone clock. Sleep `6h 42m` and steps `4,816` are labeled samples, the same every day. Nothing is read from Health Connect. The PDF is built on the phone and is not uploaded. Its copy says Amber Health already sees the summary, and the notes are in the file.

She reads and writes only her own profile, enrollment, and check-ins. She can read `clinics/AMBER` and cannot list clinics. The sentence that Amber Health sees her name and recent check-ins is copy. This prototype has no second login, so the rules grant no other reader.

## Rules check

`demo-seasons` in this command is a local emulator id. It does not create a cloud project. Java is required.

```bash
npm run test:rules
```

The app’s own Hong Kong calendar tests stay in `apps/seasons`:

```bash
cd apps/seasons
flutter analyze
flutter test
```

## Run the portal

```bash
cd apps/portal
npm install
npm run dev
```

Or from the repo root: `npm run portal:dev`. Open `http://localhost:5173`. The click-through uses `localStorage`. It does not take Firebase or Supabase keys. The Pages workflow stays static. Details: [`apps/portal/README.md`](./apps/portal/README.md).

## License

UNLICENSED / private prototype.
