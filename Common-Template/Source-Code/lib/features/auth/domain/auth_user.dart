/// Immutable representation of the active Formly user or guest session.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.displayName,
    this.email,
    this.isGuest = false,
  });

  final String id;
  final String displayName;
  final String? email;
  final bool isGuest;

  String get firstName {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    return parts.first.isEmpty ? 'Guest' : parts.first;
  }
}

/// Typed exception surfaced when authentication fails with a user-facing message.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
