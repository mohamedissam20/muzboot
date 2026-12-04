class SupabaseRestConfiguration {
  static const String authCallbackUrl = 'com.example.shopping.auth://callback';

  final String projectUrl;
  final String publishableKey;

  const SupabaseRestConfiguration({
    required this.projectUrl,
    required this.publishableKey,
  });

  const SupabaseRestConfiguration.fromEnvironment()
    : projectUrl = const String.fromEnvironment('SUPABASE_URL'),
      publishableKey = const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  bool get isConfigured {
    final Uri? projectUri = Uri.tryParse(projectUrl);
    if (projectUri == null ||
        projectUri.host.isEmpty ||
        projectUri.userInfo.isNotEmpty ||
        projectUri.hasQuery ||
        projectUri.hasFragment ||
        publishableKey.trim().isEmpty) {
      return false;
    }
    return projectUri.scheme == 'https' ||
        (projectUri.scheme == 'http' &&
            (projectUri.host == 'localhost' || projectUri.host == '127.0.0.1'));
  }

  String get normalizedProjectUrl => projectUrl.trim().endsWith('/')
      ? projectUrl.trim().substring(0, projectUrl.trim().length - 1)
      : projectUrl.trim();

  String get authUrl => '$normalizedProjectUrl/auth/v1';

  String get restUrl => '$normalizedProjectUrl/rest/v1';

  String get storageUrl => '$normalizedProjectUrl/storage/v1';
}
