import 'package:flutter/foundation.dart';

import '../../../core/models/models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthController extends ChangeNotifier {
  AuthController({required this._repository, required this._storage});

  final AuthRepository _repository;
  final TokenStorage _storage;

  AuthStatus _status = AuthStatus.unknown;
  bool _busy = false;
  String? _error;
  String? _userName;

  AuthStatus get status => _status;
  bool get busy => _busy;
  String? get error => _error;
  String? get userName => _userName;

  /// Clears the last error message (for example when switching between the
  /// login and register forms).
  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<void> bootstrap() async {
    try {
      final results = await Future.wait<dynamic>([
        _repository.restoreSession(),
        _storage.readUserName(),
      ]);
      final hasSession = results[0] as bool;
      _userName = results[1] as String?;
      _status = hasSession
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    } catch (_) {
      // A broken or unreadable secure storage must never trap the user on the
      // splash screen; treat it as a signed-out session.
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> signInWithGoogle() => _run(_repository.signInWithGoogle);

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) =>
      _run(() => _repository.signInWithEmail(email: email, password: password));

  Future<bool> register({
    required String email,
    required String password,
    required String name,
  }) => _run(
    () => _repository.registerWithEmail(
      email: email,
      password: password,
      name: name,
    ),
  );

  Future<bool> _run(Future<AuthResult> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      final result = await action();
      _userName = result.user.name;
      _status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (error) {
      _error = error.message;
      return false;
    } on NetworkException catch (error) {
      _error = error.message;
      return false;
    } catch (_) {
      _error = 'Gagal masuk. Coba lagi.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _userName = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Called by feature controllers when the API answers 401.
  Future<void> handleExpiredSession() async {
    await _repository.clearSession();
    _status = AuthStatus.unauthenticated;
    _error = 'Sesi berakhir, silakan masuk kembali.';
    notifyListeners();
  }
}
