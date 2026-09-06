/// Compile-time config from `--dart-define`. Never commit secrets.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Must match Android intent-filter / iOS URL scheme.
  static const authRedirectUrl = String.fromEnvironment(
    'SUPABASE_AUTH_REDIRECT',
    defaultValue: 'io.supabase.dailytaskai://login-callback/',
  );

  /// Google Cloud OAuth **web** client ID (serverClientId) for native Google Sign-In.
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static bool get hasGoogleServerClientId => googleServerClientId.isNotEmpty;
}
