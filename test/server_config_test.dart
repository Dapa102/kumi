import 'package:flutter_test/flutter_test.dart';
import 'package:kumi/core/config/server_config.dart';

void main() {
  group('ServerConfig.normalizeApiBaseUrl', () {
    test('adds http scheme and removes trailing slashes', () {
      expect(
        ServerConfig.normalizeApiBaseUrl(' 10.0.2.2:8000/ '),
        'http://10.0.2.2:8000',
      );
    });

    test('keeps https addresses', () {
      expect(
        ServerConfig.normalizeApiBaseUrl('https://api.example.com/'),
        'https://api.example.com',
      );
    });

    test('falls back to the platform default when empty', () {
      expect(ServerConfig.normalizeApiBaseUrl(''), isNotEmpty);
    });
  });

  group('ServerConfig.validateApiBaseUrl', () {
    test('rejects an empty address', () {
      expect(ServerConfig.validateApiBaseUrl(''), isNotNull);
    });

    test('rejects unsupported schemes', () {
      expect(
        ServerConfig.validateApiBaseUrl('ftp://example.com'),
        contains('http'),
      );
    });

    test('accepts a host without a scheme', () {
      expect(ServerConfig.validateApiBaseUrl('127.0.0.1:8000'), isNull);
    });

    test('rejects a value without a host', () {
      expect(ServerConfig.validateApiBaseUrl('http://'), isNotNull);
    });
  });
}
