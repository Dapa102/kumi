import 'package:flutter/foundation.dart';

import '../network/api_client.dart';
import 'app_config.dart';
import 'server_config.dart';

/// Owns the API address shown to the user and lets the login screen test or
/// change it. Keeping this separate from [ApiClient] makes the flow testable
/// and avoids rebuilding the client when only the address changes.
class ServerSettings extends ChangeNotifier {
  ServerSettings({required this._api, ServerConfig? storage})
    : _storage = storage ?? ServerConfig();

  final ApiClient _api;
  final ServerConfig _storage;

  bool _testing = false;
  ServerHealth? _health;
  String? _error;

  String get apiBaseUrl => _api.baseUrl;
  bool get testing => _testing;
  ServerHealth? get health => _health;
  String? get error => _error;

  /// Loads the saved address (or the platform default) into the API client.
  Future<void> load() async {
    final url = await _storage.loadApiBaseUrl();
    _api.setBaseUrl(url);
    notifyListeners();
  }

  Future<String?> save(String candidate) async {
    final validation = ServerConfig.validateApiBaseUrl(candidate);
    if (validation != null) {
      _error = validation;
      _health = null;
      notifyListeners();
      return validation;
    }

    final normalized = ServerConfig.normalizeApiBaseUrl(candidate);
    _api.setBaseUrl(normalized);
    await _storage.saveApiBaseUrl(normalized);
    _error = null;
    _health = null;
    notifyListeners();
    return null;
  }

  /// Probes [candidate] (or the active address) without saving it.
  Future<bool> test([String? candidate]) async {
    final validation = ServerConfig.validateApiBaseUrl(
      candidate ?? _api.baseUrl,
    );
    if (validation != null) {
      _error = validation;
      _health = null;
      notifyListeners();
      return false;
    }

    final target = ServerConfig.normalizeApiBaseUrl(candidate ?? _api.baseUrl);
    _testing = true;
    _error = null;
    _health = null;
    notifyListeners();

    try {
      final health = await _api.health(baseUrl: target);
      _health = health;
      _error = health.reachable ? null : health.message;
      return health.reachable;
    } finally {
      _testing = false;
      notifyListeners();
    }
  }

  Future<void> reset() async {
    await _storage.clearApiBaseUrl();
    _api.setBaseUrl(AppConfig.defaultApiBaseUrl);
    _error = null;
    _health = null;
    notifyListeners();
  }
}
