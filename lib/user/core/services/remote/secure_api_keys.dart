/// Legacy name: Firebase Web API keys below are public project identifiers,
/// not authorization secrets. Restrict them in the provider console.
class SecureApiKeys {
  static const String wepApiKey = "AIzaSyDCU-3o88WpopUiS-qJlxDqA7XUTtCzS4U";
  static const String brandsWepApiKey =
      "AIzaSyBLoMTNNB7yC4Iq8Xv61tLjkyVd60GaCjM";

  /// Public project key only; never place Supabase's secret key in a client app.
  /// Configure with --dart-define=SUPABASE_PUBLISHABLE_KEY=<public-key>.
  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
}
