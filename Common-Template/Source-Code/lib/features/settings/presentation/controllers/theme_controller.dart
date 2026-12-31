import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:formly/core/storage/formly_local_store.dart';

/// User-selectable readable text scale presets applied on top of device scale.
enum AppTextScale {
  standard('Default', 1.0),
  large('Large', 1.15),
  extraLarge('XL', 1.3);

  const AppTextScale(this.label, this.factor);

  final String label;
  final double factor;

  static AppTextScale fromName(String? name) {
    for (final scale in AppTextScale.values) {
      if (scale.name == name) return scale;
    }
    return AppTextScale.standard;
  }
}

/// Manages and persists the user's [ThemeMode], scalable text preset,
/// and high-contrast accessibility preference across the app.
class ThemeController extends ChangeNotifier {
  ThemeController({
    ThemeMode initialMode = ThemeMode.system,
    AppTextScale initialScale = AppTextScale.standard,
    bool initialHighContrast = false,
    FormlyLocalStore? localStore,
  }) : _themeMode = initialMode,
       _textScale = initialScale,
       _highContrast = initialHighContrast,
       _localStore = localStore ?? InMemoryLocalStore() {
    _hydrate();
  }

  final FormlyLocalStore _localStore;
  ThemeMode _themeMode;
  AppTextScale _textScale;
  bool _highContrast;

  ThemeMode get themeMode => _themeMode;
  AppTextScale get textScale => _textScale;
  bool get highContrast => _highContrast;

  void _hydrate() {
    final raw = _localStore.readDisplayPrefsJson();
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) return;

      final modeName = decoded['themeMode'];
      if (modeName is String) {
        for (final mode in ThemeMode.values) {
          if (mode.name == modeName) {
            _themeMode = mode;
            break;
          }
        }
      }

      final scaleName = decoded['textScale'];
      if (scaleName is String) {
        _textScale = AppTextScale.fromName(scaleName);
      }

      final hc = decoded['highContrast'];
      if (hc is bool) {
        _highContrast = hc;
      }
    } on FormatException {
      // Ignore corrupt local display preferences.
    }
  }

  void _persist() {
    final payload = jsonEncode({
      'themeMode': _themeMode.name,
      'textScale': _textScale.name,
      'highContrast': _highContrast,
    });
    unawaited(_localStore.writeDisplayPrefsJson(payload));
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _persist();
    notifyListeners();
  }

  void setTextScale(AppTextScale scale) {
    if (_textScale == scale) return;
    _textScale = scale;
    _persist();
    notifyListeners();
  }

  void setHighContrast(bool enabled) {
    if (_highContrast == enabled) return;
    _highContrast = enabled;
    _persist();
    notifyListeners();
  }
}
