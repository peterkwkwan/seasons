/// Client config from `--dart-define` or `--dart-define-from-file`.
///
/// Never put the service_role key here. The anon key is public; row access
/// is enforced in Postgres.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://YOUR_PROJECT_REF.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.placeholder',
  );

  /// Google Cloud Web OAuth client ID. Same value as Supabase Auth → Google
  /// → Client IDs. Not the Android client ID.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static bool get hasRealProject =>
      !url.contains('YOUR_PROJECT_REF') && !anonKey.contains('placeholder');

  static bool get hasGoogleClient => googleServerClientId.trim().isNotEmpty;

  static const String missingProjectMessage =
      'Sign-in needs a Supabase project. Pass SUPABASE_URL, SUPABASE_ANON_KEY, '
      'and GOOGLE_SERVER_CLIENT_ID with --dart-define or dart_defines.json.';
}
