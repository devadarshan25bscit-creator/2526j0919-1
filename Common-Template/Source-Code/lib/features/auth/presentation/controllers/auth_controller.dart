import 'package:flutter/foundation.dart';
import 'package:formly/features/auth/data/auth_repository.dart';
import 'package:formly/features/auth/domain/auth_user.dart';

/// Manages authentication state, loading indicators, and user-facing errors.
class AuthController extends ChangeNotifier {
  AuthController({required this._repository});

  final AuthRepository _repository;

  AuthUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isGuest => _currentUser?.isGuest ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(
      () => _repository.signIn(email: email, password: password),
    );
  }

  Future<bool> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    return _runAuthAction(
      () => _repository.register(
        displayName: displayName,
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> continueAsGuest({String? displayName}) async {
    return _runAuthAction(
      () => _repository.continueAsGuest(displayName: displayName),
    );
  }

  void updateProfile({
    required String displayName,
    String? email,
  }) {
    final active = _currentUser;
    if (active == null) return;
    _currentUser = active.copyWith(
      displayName: displayName.trim(),
      email: email?.trim().isEmpty ?? true ? active.email : email!.trim(),
    );
    notifyListeners();
  }

  void signOut() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _runAuthAction(Future<AuthUser> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await action();
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } on Object {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
