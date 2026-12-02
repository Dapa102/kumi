class AppConfig {
  const AppConfig._();

  /// Base URL of the Kumi API.
  /// Override with:
  ///   flutter run --dart-define=API_BASE_URL=https://api.example.com
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// Google OAuth client ID used as `serverClientId` so the ID token audience
  /// matches the backend configuration.
  static const String googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  /// Use the GraphQL layer for app data. REST remains available as a fallback,
  /// so this is a hybrid client.
  static const bool useGraphQl = bool.fromEnvironment(
    'USE_GRAPHQL',
    defaultValue: true,
  );

  static const Duration requestTimeout = Duration(seconds: 15);
  static const Duration splashMinimumDuration = Duration(milliseconds: 1200);
}
