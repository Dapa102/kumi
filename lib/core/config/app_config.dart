import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig._();

  static const String _configuredApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  /// Base URL of the Kumi API.
  ///
  /// Priority:
  /// 1. `--dart-define=API_BASE_URL=...` (explicit override).
  /// 2. Web: same host as the page, port 8000 — works for localhost, WSL IP,
  ///    and LAN access without recompiling.
  /// 3. Android emulator default: `http://10.0.2.2:8000`.
  static String get apiBaseUrl {
    if (_configuredApiBaseUrl.isNotEmpty) return _configuredApiBaseUrl;
    if (kIsWeb) {
      final origin = Uri.base;
      return '${origin.scheme}://${origin.host}:8000';
    }
    return 'http://10.0.2.2:8000';
  }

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
