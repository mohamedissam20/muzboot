class ApiKeyConfiguration {
  // Compile-time keys are extractable from a distributed app. Use public or
  // restricted client keys here, never privileged server credentials.
  static const String storedApiKey = String.fromEnvironment('API_KEY');
}
