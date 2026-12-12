import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig._();

  static const String _configuredApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  /// Base URL of the Kumi API when the user has not chosen one yet.
  ///
  /// Priority:
  /// 1. `--dart-define=API_BASE_URL=...` (explicit override).
  /// 2. Web: same host as the page. During `flutter run -d chrome` the page is
  ///    served from a local dev port, so the API is assumed on port 8000.
  /// 3. Android emulator: `http://10.0.2.2:8000` (alias for the host machine).
  /// 4. Desktop/iOS simulator: `http://127.0.0.1:8000`.
  static String get defaultApiBaseUrl {
    if (_configuredApiBaseUrl.isNotEmpty) {
      return _normalize(_configuredApiBaseUrl);
    }

    if (kIsWeb) {
      final origin = Uri.base;
      if (origin.hasAuthority && origin.host.isNotEmpty) {
        final isLocal =
            origin.host == 'localhost' ||
            origin.host == '127.0.0.1' ||
            origin.host == '::1';
        if (isLocal && origin.port != 8000) {
          return '${origin.scheme}://${origin.host}:8000';
        }
        final port = origin.hasPort ? ':${origin.port}' : '';
        return '${origin.scheme}://${origin.host}$port';
      }
      return 'http://127.0.0.1:8000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  /// Kept as an alias for call sites that only need the default.
  static String get apiBaseUrl => defaultApiBaseUrl;

  static String _normalize(String value) {
    var result = value.trim();
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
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

  /// Keep this short so an unreachable server does not leave the user waiting.
  static const Duration requestTimeout = Duration(seconds: 8);

  /// Health checks run against a user-provided address, so fail fast.
  static const Duration healthTimeout = Duration(seconds: 4);

  static const Duration splashMinimumDuration = Duration(milliseconds: 600);
}
