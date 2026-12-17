/// Compile-time environment configuration supplied via `--dart-define` or
/// `--dart-define-from-file=env.json`.
abstract final class AppEnv {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const String _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Supports either Supabase's newer `SUPABASE_PUBLISHABLE_KEY` or legacy
  /// `SUPABASE_ANON_KEY` naming.
  static String get supabasePublishableKey =>
      _publishableKey.isNotEmpty ? _publishableKey : _anonKey;

  /// True when valid Supabase credentials were provided at launch time.
  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty &&
      supabasePublishableKey.isNotEmpty &&
      !supabaseUrl.contains('YOUR_PROJECT_REF');
}
