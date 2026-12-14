import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kumi/core/network/api_client.dart';
import 'package:kumi/core/storage/token_storage.dart';
import 'package:kumi/features/auth/data/auth_repository.dart';

http.Response jsonResponse(Object body, [int status = 200]) {
  return http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );
}

Map<String, dynamic> authPayload({
  String token = 'jwt-token',
  String name = 'Rani',
}) {
  return {
    'accessToken': token,
    'tokenType': 'bearer',
    'expiresIn': 604800,
    'isNewUser': false,
    'user': {
      'id': 7,
      'email': 'rani@example.com',
      'name': name,
      'pictureUrl': null,
      'currentStreak': 4,
      'createdAt': '2026-12-01T08:00:00Z',
    },
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test(
    'signInWithEmail stores token and attaches it to later requests',
    () async {
      final captured = <http.Request>[];
      final client = MockClient((request) async {
        captured.add(request);
        if (request.url.path == '/graphql') {
          return jsonResponse({
            'data': {'loginWithPassword': authPayload()},
          });
        }
        return jsonResponse({
          'id': 7,
          'email': 'rani@example.com',
          'name': 'Rani',
          'current_streak': 4,
          'stats': {'total_tasks': 0, 'completed_tasks': 0},
        });
      });

      final api = ApiClient(client: client, baseUrl: 'http://test');
      final storage = TokenStorage();
      final repository = AuthRepository(api: api, storage: storage);

      final result = await repository.signInWithEmail(
        email: 'rani@example.com',
        password: 'rahasia123',
      );

      expect(result.accessToken, 'jwt-token');
      expect(result.user.name, 'Rani');
      expect(result.user.currentStreak, 4);
      expect(await storage.readToken(), 'jwt-token');
      expect(await storage.readUserName(), 'Rani');
      expect(await repository.hasStoredSession(), isTrue);

      await api.get('/api/v1/user/profile');
      expect(captured.last.headers['Authorization'], 'Bearer jwt-token');
      final body = jsonDecode(captured.first.body) as Map<String, dynamic>;
      expect(body['query'], contains('loginWithPassword'));
      expect(body['variables'], {
        'email': 'rani@example.com',
        'password': 'rahasia123',
      });
    },
  );

  test('registerWithEmail stores the new session', () async {
    final client = MockClient((request) async {
      return jsonResponse({
        'data': {'registerWithPassword': authPayload(name: 'Rani Baru')},
      });
    });

    final repository = AuthRepository(
      api: ApiClient(client: client, baseUrl: 'http://test'),
      storage: TokenStorage(),
    );

    final result = await repository.registerWithEmail(
      email: 'rani@example.com',
      password: 'rahasia123',
      name: 'Rani Baru',
    );

    expect(result.user.name, 'Rani Baru');
    expect(await TokenStorage().readUserName(), 'Rani Baru');
  });

  test('failed login surfaces ApiException and keeps storage empty', () async {
    final client = MockClient((request) async {
      return jsonResponse({
        'errors': [
          {
            'message': 'Email atau password salah.',
            'extensions': {'code': 'INVALID_CREDENTIALS'},
          },
        ],
      });
    });

    final storage = TokenStorage();
    final repository = AuthRepository(
      api: ApiClient(client: client, baseUrl: 'http://test'),
      storage: storage,
    );

    await expectLater(
      repository.signInWithEmail(email: 'rani@example.com', password: 'salah'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 401)
            .having((e) => e.code, 'code', 'INVALID_CREDENTIALS'),
      ),
    );
    expect(await storage.readToken(), isNull);
    expect(await repository.hasStoredSession(), isFalse);
  });

  test('clearSession removes the token and stops sending it', () async {
    FlutterSecureStorage.setMockInitialValues({'kumi_jwt': 'jwt-token'});
    final captured = <http.Request>[];
    final client = MockClient((request) async {
      captured.add(request);
      return jsonResponse({'items': <dynamic>[], 'total': 0});
    });

    final api = ApiClient(client: client, baseUrl: 'http://test');
    final repository = AuthRepository(api: api, storage: TokenStorage());

    expect(await repository.restoreSession(), isTrue);
    await api.get('/api/v1/tasks');
    expect(captured.last.headers['Authorization'], 'Bearer jwt-token');

    await repository.clearSession();

    expect(await repository.hasStoredSession(), isFalse);
    await api.get('/api/v1/tasks');
    expect(captured.last.headers.containsKey('Authorization'), isFalse);
  });
}
