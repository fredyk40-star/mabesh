/// Values supplied at build/run time with --dart-define.
///
/// Example:
///   flutter run \
///     --dart-define=SUPABASE_URL=https://your-project.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=your-anon-key
class AppConstants {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// Where the password-reset email link should land. Override in production
  /// builds with --dart-define=PASSWORD_RESET_REDIRECT_URL=https://your-domain/reset-password.
  static const String passwordResetRedirectUrl = String.fromEnvironment(
    'PASSWORD_RESET_REDIRECT_URL',
    defaultValue: 'http://localhost:3000/reset-password',
  );

  static const String appName = 'GMPC';
  static const String orgName = 'Gentil Ministry & Prayer Camp';
  static const String systemName = 'Welfare Management System';
  static const String logoAsset = 'assets/images/logo.png';

  /// Default monthly welfare contribution in Ghana Cedis.
  static const double defaultMonthlyAmount = 20;

  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
