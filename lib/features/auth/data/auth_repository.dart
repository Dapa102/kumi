import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';

class AuthRepository {
  AuthRepository({required this._api, required this._storage});

  final ApiClient _api;
  final TokenStorage _storage;

  Future<void>? _googleInitialization;
  bool _googleReady = false;

  /// `GoogleSignIn.initialize()` must be called exactly once. Later calls
  /// reuse the same future instead of re-initializing the plugin.
  Future<void> _ensureGoogleInitialized() async {
    if (_googleReady) return;
    final pending = _googleInitialization ??= GoogleSignIn.instance.initialize(
      serverClientId: AppConfig.googleClientId,
    );
    try {
      await pending;
      _googleReady = true;
    } catch (_) {
      _googleInitialization = null;
      rethrow;
    }
  }

  Future<bool> hasStoredSession() async {
    final token = await _storage.readToken();
    return token != null && token.isNotEmpty;
  }

  Future<AuthResult> registerWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    final AuthResult result;
    if (AppConfig.useGraphQl) {
      final data = await _api.graphql(
        '''
        mutation RegisterWithPassword(\$email: String!, \$password: String!, \$name: String!) {
          registerWithPassword(email: \$email, password: \$password, name: \$name) {
            accessToken
            tokenType
            expiresIn
            isNewUser
            user {
              id
              email
              name
              pictureUrl
              currentStreak
              createdAt
            }
          }
        }
        ''',
        variables: {'email': email, 'password': password, 'name': name},
      );
      result = AuthResult.fromJson(
        _snake(data['registerWithPassword'] as Map<String, dynamic>),
      );
    } else {
      final response = await _api.post(
        '/api/v1/auth/register',
        body: {'email': email, 'password': password, 'name': name},
      );
      result = AuthResult.fromJson(response as Map<String, dynamic>);
    }

    await _storeSession(result);
    return result;
  }

  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final AuthResult result;
    if (AppConfig.useGraphQl) {
      final data = await _api.graphql(
        '''
        mutation LoginWithPassword(\$email: String!, \$password: String!) {
          loginWithPassword(email: \$email, password: \$password) {
            accessToken
            tokenType
            expiresIn
            isNewUser
            user {
              id
              email
              name
              pictureUrl
              currentStreak
              createdAt
            }
          }
        }
        ''',
        variables: {'email': email, 'password': password},
      );
      result = AuthResult.fromJson(
        _snake(data['loginWithPassword'] as Map<String, dynamic>),
      );
    } else {
      final response = await _api.post(
        '/api/v1/auth/login',
        body: {'email': email, 'password': password},
      );
      result = AuthResult.fromJson(response as Map<String, dynamic>);
    }

    await _storeSession(result);
    return result;
  }

  Future<AuthResult> signInWithGoogle() async {
    await _ensureGoogleInitialized();

    final googleSignIn = GoogleSignIn.instance;
    final account = await googleSignIn.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const NetworkException('ID Token Google tidak tersedia.');
    }

    final AuthResult result;
    if (AppConfig.useGraphQl) {
      final data = await _api.graphql(
        '''
        mutation LoginWithGoogle(\$idToken: String!) {
          loginWithGoogle(idToken: \$idToken) {
            accessToken
            tokenType
            expiresIn
            isNewUser
            user {
              id
              email
              name
              pictureUrl
              currentStreak
              createdAt
            }
          }
        }
        ''',
        variables: {'idToken': idToken},
      );
      result = AuthResult.fromJson(
        _snake(data['loginWithGoogle'] as Map<String, dynamic>),
      );
    } else {
      final response = await _api.post(
        '/api/v1/auth/google',
        body: {'id_token': idToken},
      );
      result = AuthResult.fromJson(response as Map<String, dynamic>);
    }

    await _storeSession(result);
    return result;
  }

  Future<void> _storeSession(AuthResult result) async {
    await _storage.saveToken(result.accessToken);
    await _storage.saveUserName(result.user.name);
    _api.setToken(result.accessToken);
  }

  Future<bool> restoreSession() async {
    final token = await _storage.readToken();
    _api.setToken(token);
    return token != null && token.isNotEmpty;
  }

  Future<void> restoreToken() async {
    final token = await _storage.readToken();
    _api.setToken(token);
  }

  Future<void> signOut() async {
    if (_googleReady) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Ignore: local session cleanup must always succeed.
      }
    }
    await _storage.clear();
    _api.setToken(null);
  }

  Future<void> clearSession() async {
    await _storage.clear();
    _api.setToken(null);
  }

  Map<String, dynamic> _snake(Map<String, dynamic> json) {
    return json.map((key, value) {
      final snakeKey = key.replaceAllMapped(
        RegExp(r'[A-Z]'),
        (match) => '_${match[0]!.toLowerCase()}',
      );
      return MapEntry(snakeKey, _snakeValue(value));
    });
  }

  dynamic _snakeValue(dynamic value) {
    if (value is Map<String, dynamic>) return _snake(value);
    if (value is List) return value.map(_snakeValue).toList();
    return value;
  }
}
