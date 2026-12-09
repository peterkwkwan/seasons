# Seasons patient app

Android diary. Application id `com.seasons.seasons_app` (not registered on Play).

How to run, and what still has to be pasted into Supabase and Google Cloud, is in the [root README](../../README.md). Schema for the new Supabase project: [`supabase/seasons/schema.sql`](../../supabase/seasons/schema.sql).

```bash
flutter pub get
cp dart_defines.example.json dart_defines.json
flutter run --dart-define-from-file=dart_defines.json
```

`dart_defines.json` stays off git. The anon key is the only Supabase key this app accepts.
