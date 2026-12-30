/// Reads environment and Supabase credentials from --dart-define at build time.
class SupabaseConfig {
  SupabaseConfig._();

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static const String stagingProjectRef = 'gxzzeceszdvinzicfsuh';
  static const String productionProjectRef = 'lqfpeookpjtbiuhlhjut';

  static bool get isStaging => environment == 'staging';

  static void validate() {
    if (!const {'development', 'staging', 'production'}.contains(environment)) {
      throw StateError(
        'APP_ENV must be development, staging, or production.',
      );
    }
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'Set SUPABASE_URL and SUPABASE_ANON_KEY for this build.',
      );
    }

    final uri = Uri.tryParse(supabaseUrl);
    if (uri == null || !uri.hasAuthority) {
      throw StateError('SUPABASE_URL is not a valid URL.');
    }
    final isLoopback = const {'localhost', '127.0.0.1', '::1'}
        .contains(uri.host.toLowerCase());
    if (environment == 'development' &&
        (uri.scheme != 'http' || !isLoopback)) {
      throw StateError(
        'Development builds must use a local Supabase URL.',
      );
    }
    if (environment == 'staging' &&
        (uri.scheme != 'https' ||
            uri.host != '$stagingProjectRef.supabase.co')) {
      throw StateError(
        'Staging builds must use the nipanze-staging Supabase project.',
      );
    }
    if (environment == 'production' &&
        (uri.scheme != 'https' ||
            uri.host != '$productionProjectRef.supabase.co')) {
      throw StateError(
        'Production builds must use the original Nipanze Supabase project.',
      );
    }
  }
}
