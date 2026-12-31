import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Contract for persisting Formly user data locally on device.
abstract interface class FormlyLocalStore {
  List<String>? readSavedGuideIds();
  Future<void> writeSavedGuideIds(List<String> ids);

  Map<String, int> readRecentlyViewedMillis();
  Future<void> writeRecentlyViewedMillis(Map<String, int> values);

  Map<String, Map<int, String>> readDocumentStatuses();
  Future<void> writeDocumentStatuses(Map<String, Map<int, String>> values);

  Map<String, Set<int>> readCompletedSteps();
  Future<void> writeCompletedSteps(Map<String, Set<int>> values);

  Map<String, int> readActiveSteps();
  Future<void> writeActiveSteps(Map<String, int> values);

  List<String>? readRecentSearches();
  Future<void> writeRecentSearches(List<String> terms);

  String? readRemindersJson();
  Future<void> writeRemindersJson(String json);

  String? readNotificationPrefsJson();
  Future<void> writeNotificationPrefsJson(String json);

  String? readQuizStatsJson();
  Future<void> writeQuizStatsJson(String json);

  String? readLearningActivityJson();
  Future<void> writeLearningActivityJson(String json);

  String? readProfilePrefsJson();
  Future<void> writeProfilePrefsJson(String json);

  String? readDisplayPrefsJson();
  Future<void> writeDisplayPrefsJson(String json);
}

/// Safe in-memory [FormlyLocalStore] used as a default fallback and in unit tests.
class InMemoryLocalStore implements FormlyLocalStore {
  List<String>? _savedGuideIds;
  Map<String, int> _recentlyViewed = {};
  Map<String, Map<int, String>> _documentStatuses = {};
  Map<String, Set<int>> _completedSteps = {};
  Map<String, int> _activeSteps = {};
  List<String>? _recentSearches;
  String? _remindersJson;
  String? _notificationPrefsJson;
  String? _quizStatsJson;
  String? _learningActivityJson;
  String? _profilePrefsJson;
  String? _displayPrefsJson;

  @override
  List<String>? readSavedGuideIds() => _savedGuideIds == null
      ? null
      : List<String>.of(_savedGuideIds!);

  @override
  Future<void> writeSavedGuideIds(List<String> ids) async {
    _savedGuideIds = List<String>.of(ids);
  }

  @override
  Map<String, int> readRecentlyViewedMillis() =>
      Map<String, int>.of(_recentlyViewed);

  @override
  Future<void> writeRecentlyViewedMillis(Map<String, int> values) async {
    _recentlyViewed = Map<String, int>.of(values);
  }

  @override
  Map<String, Map<int, String>> readDocumentStatuses() {
    return {
      for (final entry in _documentStatuses.entries)
        entry.key: Map<int, String>.of(entry.value),
    };
  }

  @override
  Future<void> writeDocumentStatuses(
    Map<String, Map<int, String>> values,
  ) async {
    _documentStatuses = {
      for (final entry in values.entries)
        entry.key: Map<int, String>.of(entry.value),
    };
  }

  @override
  Map<String, Set<int>> readCompletedSteps() {
    return {
      for (final entry in _completedSteps.entries)
        entry.key: Set<int>.of(entry.value),
    };
  }

  @override
  Future<void> writeCompletedSteps(Map<String, Set<int>> values) async {
    _completedSteps = {
      for (final entry in values.entries)
        entry.key: Set<int>.of(entry.value),
    };
  }

  @override
  Map<String, int> readActiveSteps() => Map<String, int>.of(_activeSteps);

  @override
  Future<void> writeActiveSteps(Map<String, int> values) async {
    _activeSteps = Map<String, int>.of(values);
  }

  @override
  List<String>? readRecentSearches() => _recentSearches == null
      ? null
      : List<String>.of(_recentSearches!);

  @override
  Future<void> writeRecentSearches(List<String> terms) async {
    _recentSearches = List<String>.of(terms);
  }

  @override
  String? readRemindersJson() => _remindersJson;

  @override
  Future<void> writeRemindersJson(String json) async {
    _remindersJson = json;
  }

  @override
  String? readNotificationPrefsJson() => _notificationPrefsJson;

  @override
  Future<void> writeNotificationPrefsJson(String json) async {
    _notificationPrefsJson = json;
  }

  @override
  String? readQuizStatsJson() => _quizStatsJson;

  @override
  Future<void> writeQuizStatsJson(String json) async {
    _quizStatsJson = json;
  }

  @override
  String? readLearningActivityJson() => _learningActivityJson;

  @override
  Future<void> writeLearningActivityJson(String json) async {
    _learningActivityJson = json;
  }

  @override
  String? readProfilePrefsJson() => _profilePrefsJson;

  @override
  Future<void> writeProfilePrefsJson(String json) async {
    _profilePrefsJson = json;
  }

  @override
  String? readDisplayPrefsJson() => _displayPrefsJson;

  @override
  Future<void> writeDisplayPrefsJson(String json) async {
    _displayPrefsJson = json;
  }
}

/// Persistent [FormlyLocalStore] backed by [SharedPreferences].
class SharedPreferencesLocalStore implements FormlyLocalStore {
  SharedPreferencesLocalStore(this._prefs);

  static const String _kSavedGuides = 'formly.saved_guides';
  static const String _kRecentlyViewed = 'formly.recently_viewed';
  static const String _kDocumentStatuses = 'formly.document_statuses';
  static const String _kCompletedSteps = 'formly.completed_steps';
  static const String _kActiveSteps = 'formly.active_steps';
  static const String _kRecentSearches = 'formly.recent_searches';
  static const String _kReminders = 'formly.reminders';
  static const String _kNotificationPrefs = 'formly.notification_prefs';
  static const String _kQuizStats = 'formly.quiz_stats';
  static const String _kLearningActivity = 'formly.learning_activity';
  static const String _kProfilePrefs = 'formly.profile_prefs';
  static const String _kDisplayPrefs = 'formly.display_prefs';

  final SharedPreferences _prefs;

  static Future<SharedPreferencesLocalStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPreferencesLocalStore(prefs);
  }

  @override
  List<String>? readSavedGuideIds() {
    return _prefs.getStringList(_kSavedGuides);
  }

  @override
  Future<void> writeSavedGuideIds(List<String> ids) async {
    await _prefs.setStringList(_kSavedGuides, ids);
  }

  @override
  Map<String, int> readRecentlyViewedMillis() {
    final raw = _prefs.getString(_kRecentlyViewed);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) return {};
      return {
        for (final entry in decoded.entries)
          if (entry.key is String && entry.value is int)
            entry.key! as String: entry.value! as int,
      };
    } on FormatException {
      return {};
    }
  }

  @override
  Future<void> writeRecentlyViewedMillis(Map<String, int> values) async {
    await _prefs.setString(_kRecentlyViewed, jsonEncode(values));
  }

  @override
  Map<String, Map<int, String>> readDocumentStatuses() {
    final raw = _prefs.getString(_kDocumentStatuses);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) return {};
      final result = <String, Map<int, String>>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        final inner = entry.value;
        if (key is! String || inner is! Map<Object?, Object?>) continue;
        final parsed = <int, String>{};
        for (final item in inner.entries) {
          final index = int.tryParse('${item.key}');
          if (index != null && item.value is String) {
            parsed[index] = item.value! as String;
          }
        }
        if (parsed.isNotEmpty) result[key] = parsed;
      }
      return result;
    } on FormatException {
      return {};
    }
  }

  @override
  Future<void> writeDocumentStatuses(
    Map<String, Map<int, String>> values,
  ) async {
    final encoded = {
      for (final entry in values.entries)
        entry.key: {
          for (final item in entry.value.entries) '${item.key}': item.value,
        },
    };
    await _prefs.setString(_kDocumentStatuses, jsonEncode(encoded));
  }

  @override
  Map<String, Set<int>> readCompletedSteps() {
    final raw = _prefs.getString(_kCompletedSteps);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) return {};
      final result = <String, Set<int>>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        final list = entry.value;
        if (key is! String || list is! List<Object?>) continue;
        final indices = <int>{
          for (final value in list)
            if (value is int) value,
        };
        if (indices.isNotEmpty) result[key] = indices;
      }
      return result;
    } on FormatException {
      return {};
    }
  }

  @override
  Future<void> writeCompletedSteps(Map<String, Set<int>> values) async {
    final encoded = {
      for (final entry in values.entries)
        entry.key: entry.value.toList(growable: false),
    };
    await _prefs.setString(_kCompletedSteps, jsonEncode(encoded));
  }

  @override
  Map<String, int> readActiveSteps() {
    final raw = _prefs.getString(_kActiveSteps);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) return {};
      return {
        for (final entry in decoded.entries)
          if (entry.key is String && entry.value is int)
            entry.key! as String: entry.value! as int,
      };
    } on FormatException {
      return {};
    }
  }

  @override
  Future<void> writeActiveSteps(Map<String, int> values) async {
    await _prefs.setString(_kActiveSteps, jsonEncode(values));
  }

  @override
  List<String>? readRecentSearches() {
    return _prefs.getStringList(_kRecentSearches);
  }

  @override
  Future<void> writeRecentSearches(List<String> terms) async {
    await _prefs.setStringList(_kRecentSearches, terms);
  }

  @override
  String? readRemindersJson() => _prefs.getString(_kReminders);

  @override
  Future<void> writeRemindersJson(String json) async {
    await _prefs.setString(_kReminders, json);
  }

  @override
  String? readNotificationPrefsJson() => _prefs.getString(_kNotificationPrefs);

  @override
  Future<void> writeNotificationPrefsJson(String json) async {
    await _prefs.setString(_kNotificationPrefs, json);
  }

  @override
  String? readQuizStatsJson() => _prefs.getString(_kQuizStats);

  @override
  Future<void> writeQuizStatsJson(String json) async {
    await _prefs.setString(_kQuizStats, json);
  }

  @override
  String? readLearningActivityJson() => _prefs.getString(_kLearningActivity);

  @override
  Future<void> writeLearningActivityJson(String json) async {
    await _prefs.setString(_kLearningActivity, json);
  }

  @override
  String? readProfilePrefsJson() => _prefs.getString(_kProfilePrefs);

  @override
  Future<void> writeProfilePrefsJson(String json) async {
    await _prefs.setString(_kProfilePrefs, json);
  }

  @override
  String? readDisplayPrefsJson() => _prefs.getString(_kDisplayPrefs);

  @override
  Future<void> writeDisplayPrefsJson(String json) async {
    await _prefs.setString(_kDisplayPrefs, json);
  }
}
