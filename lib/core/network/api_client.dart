import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message, {this.fields});

  final int statusCode;
  final String code;
  final String message;
  final Map<String, String>? fields;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'ApiException($statusCode, $code, $message)';
}

class NetworkException implements Exception {
  const NetworkException([this.message = 'Tidak dapat terhubung ke server.']);

  final String message;

  @override
  String toString() => message;
}

/// Result of a `/health` probe. [reachable] means the server answered at all;
/// [healthy] means both the API and its database are ready.
class ServerHealth {
  const ServerHealth({
    required this.reachable,
    required this.databaseOk,
    this.version,
    this.message,
  });

  final bool reachable;
  final bool databaseOk;
  final String? version;
  final String? message;

  bool get healthy => reachable && databaseOk;
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = _normalize(baseUrl ?? AppConfig.defaultApiBaseUrl);

  final http.Client _client;
  String _baseUrl;

  String? _token;

  String get baseUrl => _baseUrl;

  void setBaseUrl(String value) => _baseUrl = _normalize(value);

  void setToken(String? token) => _token = token;

  static String _normalize(String value) {
    var result = value.trim();
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // Backend uses this to compute the user's local calendar day.
      'X-Timezone-Offset': '${DateTime.now().timeZoneOffset.inMinutes}',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    return _send(() => _client.get(uri, headers: _headers()));
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final uri = Uri.parse('$_baseUrl$path');
    return _send(
      () => _client.post(
        uri,
        headers: _headers(),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> put(String path, {Object? body}) async {
    final uri = Uri.parse('$_baseUrl$path');
    return _send(
      () => _client.put(
        uri,
        headers: _headers(),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    final uri = Uri.parse('$_baseUrl$path');
    return _send(
      () => _client.patch(
        uri,
        headers: _headers(),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> delete(String path) async {
    final uri = Uri.parse('$_baseUrl$path');
    return _send(() => _client.delete(uri, headers: _headers()));
  }

  /// Probes `GET /health` without throwing. Used by the in-app server picker.
  Future<ServerHealth> health({String? baseUrl, Duration? timeout}) async {
    final target = _normalize(baseUrl ?? _baseUrl);
    final limit = timeout ?? AppConfig.healthTimeout;
    try {
      final response = await _client
          .get(
            Uri.parse('$target/health'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(limit);

      Map<String, dynamic>? payload;
      if (response.body.isNotEmpty) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) payload = decoded;
        } catch (_) {
          // A non-JSON health response still means the host is reachable.
        }
      }

      final database = payload?['database']?.toString();
      final healthy = response.statusCode == 200 && database == 'ok';
      final message = healthy
          ? null
          : response.statusCode == 503
          ? 'Server terjangkau, tetapi database belum siap.'
          : 'Server menjawab dengan status ${response.statusCode}.';

      return ServerHealth(
        reachable: true,
        databaseOk: healthy,
        version: payload?['version']?.toString(),
        message: message,
      );
    } on TimeoutException {
      return ServerHealth(
        reachable: false,
        databaseOk: false,
        message: 'Server tidak merespons dalam ${limit.inSeconds} detik.',
      );
    } catch (error) {
      return ServerHealth(
        reachable: false,
        databaseOk: false,
        message: _networkMessage(error, target),
      );
    }
  }

  /// Executes a GraphQL operation against `/graphql`.
  ///
  /// GraphQL always answers with HTTP 200 for domain errors, so the standard
  /// error envelope is translated into [ApiException] to keep controllers
  /// transport-agnostic.
  Future<Map<String, dynamic>> graphql(
    String query, {
    Map<String, dynamic>? variables,
  }) async {
    final uri = Uri.parse('$_baseUrl/graphql');
    final decoded = await _send(
      () => _client.post(
        uri,
        headers: _headers(),
        body: jsonEncode({'query': query, 'variables': variables ?? {}}),
      ),
    );

    final payload = decoded as Map<String, dynamic>? ?? const {};
    final errors = payload['errors'] as List<dynamic>?;
    if (errors != null && errors.isNotEmpty) {
      final first = errors.first as Map<String, dynamic>;
      final extensions =
          first['extensions'] as Map<String, dynamic>? ?? const {};
      final code = (extensions['code'] ?? 'ERROR').toString();
      final rawFields = extensions['fields'];
      final fields = rawFields is Map
          ? rawFields.map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            )
          : null;
      final statusCode = switch (code) {
        'UNAUTHORIZED' ||
        'TOKEN_EXPIRED' ||
        'INVALID_GOOGLE_TOKEN' ||
        'INVALID_CREDENTIALS' ||
        'EMAIL_NOT_VERIFIED' => 401,
        'NOT_FOUND' => 404,
        'EMAIL_ALREADY_REGISTERED' => 409,
        'RATE_LIMITED' => 429,
        'INTERNAL_ERROR' => 500,
        _ => 422,
      };
      throw ApiException(
        statusCode,
        code,
        (first['message'] ?? 'Terjadi kesalahan.').toString(),
        fields: fields,
      );
    }

    return payload['data'] as Map<String, dynamic>? ?? const {};
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    late http.Response response;
    try {
      response = await request().timeout(AppConfig.requestTimeout);
    } on TimeoutException {
      throw NetworkException(
        'Server tidak merespons dalam ${AppConfig.requestTimeout.inSeconds} '
        'detik. Periksa alamat $_baseUrl dan koneksi internet.',
      );
    } catch (error) {
      throw NetworkException(_networkMessage(error));
    }

    if (response.statusCode == 204) return null;

    dynamic decoded;
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final detail = decoded is Map<String, dynamic> ? decoded['detail'] : null;
    if (detail is Map<String, dynamic>) {
      final rawFields = detail['fields'];
      final fields = rawFields is Map
          ? rawFields.map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            )
          : null;
      throw ApiException(
        response.statusCode,
        (detail['code'] ?? 'ERROR').toString(),
        (detail['message'] ?? 'Terjadi kesalahan.').toString(),
        fields: fields,
      );
    }

    throw ApiException(
      response.statusCode,
      'ERROR',
      'Terjadi kesalahan. Coba lagi.',
    );
  }

  /// Turns low-level transport failures into messages a user can act on.
  String _networkMessage(Object error, [String? target]) {
    final address = target ?? _baseUrl;
    final text = error.toString().toLowerCase();

    if (text.contains('certificate') ||
        text.contains('handshake') ||
        text.contains('ssl')) {
      return 'Sertifikat server tidak valid. Untuk lokal gunakan http://, '
          'atau pasang sertifikat HTTPS yang tepercaya.';
    }
    if (text.contains('failed host lookup') ||
        text.contains('nodename nor servname') ||
        text.contains('no address associated')) {
      return 'Alamat server "$address" tidak ditemukan. Periksa penulisannya.';
    }
    if (text.contains('connection refused') ||
        text.contains('socketexception') ||
        text.contains('connection closed') ||
        text.contains('connection reset') ||
        text.contains('network is unreachable')) {
      return 'Tidak dapat terhubung ke server di $address. '
          'Pastikan backend berjalan dan port-nya terbuka.';
    }
    return 'Tidak dapat terhubung ke server di $address. '
        'Periksa koneksi dan alamat server.';
  }
}
