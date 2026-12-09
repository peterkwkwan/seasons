# seasons

Hong Kong menopause follow-up. The patient keeps one diary. The clinic pays; she does not, and no price is shown. English UI. A calendar day is a day in Asia/Hong_Kong.

`AMBER` confirms Amber Health. While that enrollment is active, Amber Health can see her name and her recent check-ins. If she leaves, or the clinic cancels, she keeps the diary. This prototype has no screen that ends an enrollment, no clinic dashboard, and no staff login.

Symptom tracking, not a diagnosis.

## Repo layout

| Path | Role |
| --- | --- |
| `apps/seasons` | Flutter Android patient app (`com.seasons.seasons_app`, not registered) |
| `apps/portal` | Vite clinic-nav portal. Left as it was. No clinic UI was added for this diary. |
| `supabase/seasons/schema.sql` | Schema for a **new** Supabase project: clinics, profiles, enrollments, check-ins, RLS |
| `supabase/migrations` | Previous clinic-nav project. Do not apply these to the patient project. |
| `docs/` | Notes from the previous care-navigation prototype. The Android app that lived in `apps/mobile` (`com.femm.femm_app`) has been removed. |

## Run the patient app

Flutter 3.35+ (this tree was analyzed on Flutter 3.50 / Dart 3.14). Android SDK for a device or emulator.

```bash
cd apps/seasons
flutter pub get
cp dart_defines.example.json dart_defines.json
flutter run --dart-define-from-file=dart_defines.json
```

Or pass the three flags directly:

```bash
cd apps/seasons
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

Without those values the app still opens. **Continue with Google** stays on the welcome screen and says what is missing. `dart_defines.json` is gitignored. Do not commit it, and do not put the **service_role** key in the app or in git.

## What Peter still has to paste in

This machine could not create the Supabase project. Create a **new** project (do not reuse clinic-nav). Then:

1. **Project Settings → API:** copy the project URL and the **anon** key into `SUPABASE_URL` and `SUPABASE_ANON_KEY`.
2. **SQL editor:** run [`supabase/seasons/schema.sql`](./supabase/seasons/schema.sql) once. It seeds Amber Health with code `AMBER` in Hong Kong. It does not grant another login access to her rows.
3. **Google Cloud:** OAuth consent, a **Web** client whose redirect is `https://YOUR_PROJECT_REF.supabase.co/auth/v1/callback`, and an **Android** client for package `com.seasons.seasons_app` plus the debug SHA-1. The Web client ID is `GOOGLE_SERVER_CLIENT_ID`. The Android client ID is not that value.
4. **Supabase → Authentication → Providers → Google:** paste the Web client ID and secret, and turn **Skip nonce check** on. That is required for `google_sign_in` on Android.

Flow once those are in place: Continue with Google, then the clinic code. `AMBER` in any letter case confirms Amber Health. A blank code stays on that screen (“Enter the code from your clinic.”). Any other code stays there (“That code does not match a clinic.”). Join opens Today. A later launch with an active enrollment opens Today.

One check-in per Hong Kong day. She can change today’s six scores, period, and note until that date ends. Earlier days stay as saved. Sleep `6h 42m` and steps `4,816` are labeled samples, the same every day. Nothing is read from Health Connect. The PDF is built on the phone and is not uploaded. Its copy says Amber Health already sees the summary, and the notes are in the file.

## Run the portal

```bash
cd apps/portal
npm install
npm run dev
```

Or from the repo root: `npm run portal:dev`. Open `http://localhost:5173`. Details: [`apps/portal/README.md`](./apps/portal/README.md).

## License

UNLICENSED / private prototype.
