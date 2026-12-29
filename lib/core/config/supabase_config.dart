/// Supabase project configuration.
///
/// Pass credentials at build/run time via:
/// `flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY`
///
/// When left empty, the app runs seamlessly in Offline-First Local Mode using
/// SharedPreferences while keeping the exact same data model as `supabase/schema.sql`.
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isConfigured => url.trim().isNotEmpty && anonKey.trim().isNotEmpty;
}
