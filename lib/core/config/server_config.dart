import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app_config.dart';

/// Persists the user's chosen API base URL.
///
/// The value is not a secret, but secure storage is already a dependency and
/// works on every platform the app targets.
class ServerConfig {
  ServerConfig({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _apiBaseUrlKey = 'kumi_api_base_url';

  final FlutterSecureStorage _storage;

  Future<String> loadApiBaseUrl() async {
    try {
      final stored = await _storage.read(key: _apiBaseUrlKey);
      if (stored != null && stored.trim().isNotEmpty) {
        return normalizeApiBaseUrl(stored);
      }
    } catch (_) {
      // Storage can be unavailable (for example on a bare Linux desktop);
      // fall back to the platform default instead of blocking startup.
    }
    return AppConfig.defaultApiBaseUrl;
  }

  Future<void> saveApiBaseUrl(String url) =>
      _storage.write(key: _apiBaseUrlKey, value: normalizeApiBaseUrl(url));

  Future<void> clearApiBaseUrl() => _storage.delete(key: _apiBaseUrlKey);

  /// Adds a scheme when missing and removes trailing slashes.
  static String normalizeApiBaseUrl(String raw) {
    var value = raw.trim();
    if (value.isEmpty) return AppConfig.defaultApiBaseUrl;
    if (!value.contains('://')) value = 'http://$value';
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }

  /// Returns a human-readable validation error, or null when the URL is fine.
  static String? validateApiBaseUrl(String raw) {
    if (raw.trim().isEmpty) return 'Alamat server wajib diisi.';

    final value = normalizeApiBaseUrl(raw);
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority ||
        uri.host.isEmpty) {
      return 'Alamat tidak valid. Contoh: http://10.0.2.2:8000';
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return 'Gunakan alamat yang diawali http:// atau https://.';
    }
    return null;
  }
}
