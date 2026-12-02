import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';

class AuthRepository {
  AuthRepository({required this._api, required this._storage});

  final ApiClient _api;
  final TokenStorage _storage;

  Future<bool> hasStoredSession() async {
    final token = await _storage.readToken();
    return token != null && token.isNotEmpty;
  }

  Future<AuthResult?> signInWithGoogle() async {
    final googleSignIn = GoogleSignIn.instance;
    await googleSignIn.initialize(serverClientId: AppConfig.googleClientId);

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

    await _storage.saveToken(result.accessToken);
    await _storage.saveUserName(result.user.name);
    _api.setToken(result.accessToken);
    return result;
  }

  Future<void> restoreToken() async {
    final token = await _storage.readToken();
    _api.setToken(token);
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Ignore: local session cleanup must always succeed.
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
