import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/auth/domain/auth_user.dart';
import 'package:formly/features/profile/domain/profile_preferences.dart';

/// Persists editable profile details and display language preferences locally.
class ProfileController extends ChangeNotifier {
  ProfileController({FormlyLocalStore? localStore})
    : _localStore = localStore ?? InMemoryLocalStore() {
    _hydrate();
  }

  final FormlyLocalStore _localStore;
  ProfileDetails _details = const ProfileDetails();

  ProfileDetails get details => _details;
  AppLanguage get language => _details.language;

  void _hydrate() {
    final raw = _localStore.readProfilePrefsJson();
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<Object?, Object?>) {
        _details = ProfileDetails.fromJson(decoded);
      }
    } on FormatException {
      _details = const ProfileDetails();
    }
  }

  void _persist() {
    unawaited(_localStore.writeProfilePrefsJson(jsonEncode(_details.toJson())));
  }

  String resolveDisplayName(AuthUser? user) {
    if (_details.displayName.trim().isNotEmpty) {
      return _details.displayName.trim();
    }
    return user?.displayName ?? 'Guest Explorer';
  }

  String resolveEmail(AuthUser? user) {
    if (_details.email.trim().isNotEmpty) {
      return _details.email.trim();
    }
    return user?.email ?? '';
  }

  void saveDetails({
    required String displayName,
    String email = '',
    String phone = '',
    String bio = '',
  }) {
    _details = _details.copyWith(
      displayName: displayName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      bio: bio.trim(),
    );
    _persist();
    notifyListeners();
  }

  void setLanguage(AppLanguage language) {
    if (_details.language == language) return;
    _details = _details.copyWith(language: language);
    _persist();
    notifyListeners();
  }
}
