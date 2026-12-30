import 'package:formly/features/auth/domain/auth_user.dart';

/// Contract for Formly authentication operations.
///
/// Swap in Firebase Auth, Supabase, or a REST backend without changing
/// controllers or screens.
abstract interface class AuthRepository {
  Future<AuthUser> signIn({
    required String email,
    required String password,
  });

  Future<AuthUser> register({
    required String displayName,
    required String email,
    required String password,
  });

  Future<AuthUser> continueAsGuest({String? displayName});
}

class _StoredAccount {
  const _StoredAccount({
    required this.user,
    required this.password,
  });

  final AuthUser user;
  final String password;
}

/// Local in-memory [AuthRepository] seeded with a demo account for instant testing.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({
    this.simulatedDelay = const Duration(milliseconds: 280),
  }) : _accounts = {
         demoEmail: const _StoredAccount(
           user: AuthUser(
             id: 'user-demo',
             displayName: 'Alex Morgan',
             email: demoEmail,
           ),
           password: demoPassword,
         ),
       };

  static const String demoEmail = 'demo@formly.app';
  static const String demoPassword = 'Formly123';

  final Duration simulatedDelay;
  final Map<String, _StoredAccount> _accounts;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final normalized = email.trim().toLowerCase();
    final record = _accounts[normalized];
    if (record == null) {
      throw const AuthException(
        'No account found for this email. Try creating an account or use guest access.',
      );
    }
    if (record.password != password) {
      throw const AuthException(
        'Incorrect password. Please double-check and try again.',
      );
    }
    return record.user;
  }

  @override
  Future<AuthUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final normalized = email.trim().toLowerCase();
    if (_accounts.containsKey(normalized)) {
      throw const AuthException(
        'An account with this email already exists. Please sign in instead.',
      );
    }

    final user = AuthUser(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      displayName: displayName.trim(),
      email: normalized,
    );
    _accounts[normalized] = _StoredAccount(user: user, password: password);
    return user;
  }

  @override
  Future<AuthUser> continueAsGuest({String? displayName}) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final trimmed = displayName?.trim() ?? '';
    return AuthUser(
      id: 'guest-${DateTime.now().microsecondsSinceEpoch}',
      displayName: trimmed.isEmpty ? 'Guest' : trimmed,
      isGuest: true,
    );
  }
}
