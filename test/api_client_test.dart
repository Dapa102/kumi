import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kumi/core/network/api_client.dart';

void main() {
  test('health reports a ready server', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/health');
      return http.Response(
        jsonEncode({'status': 'ok', 'database': 'ok', 'version': '1.0.0'}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final api = ApiClient(client: client, baseUrl: 'http://127.0.0.1:8000/');
    expect(api.baseUrl, 'http://127.0.0.1:8000');

    final health = await api.health();
    expect(health.reachable, isTrue);
    expect(health.healthy, isTrue);
    expect(health.version, '1.0.0');
  });

  test('health reports a reachable server with a database problem', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({'status': 'degraded', 'database': 'error'}),
        503,
      );
    });

    final api = ApiClient(client: client, baseUrl: 'http://127.0.0.1:8000');
    final health = await api.health();

    expect(health.reachable, isTrue);
    expect(health.databaseOk, isFalse);
    expect(health.healthy, isFalse);
    expect(health.message, contains('database'));
  });

  test('health reports an unreachable host without throwing', () async {
    final client = MockClient((request) async {
      throw http.ClientException('Connection refused');
    });

    final api = ApiClient(client: client, baseUrl: 'http://127.0.0.1:8000');
    final health = await api.health();

    expect(health.reachable, isFalse);
    expect(health.healthy, isFalse);
    expect(health.message, contains('Tidak dapat terhubung'));
  });

  test('setBaseUrl updates the address used by requests', () async {
    late Uri captured;
    final client = MockClient((request) async {
      captured = request.url;
      return http.Response('{}', 200);
    });

    final api = ApiClient(client: client, baseUrl: 'http://one:8000');
    api.setBaseUrl('http://two:8000/');
    await api.get('/health');

    expect(api.baseUrl, 'http://two:8000');
    expect(captured.host, 'two');
    expect(captured.path, '/health');
  });
}
