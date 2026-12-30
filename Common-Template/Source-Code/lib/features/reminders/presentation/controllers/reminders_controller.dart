import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/reminders/domain/reminder_models.dart';

/// Manages optional reminders and notification preferences persisted locally.
class RemindersController extends ChangeNotifier {
  RemindersController({FormlyLocalStore? localStore})
    : _localStore = localStore ?? InMemoryLocalStore() {
    _hydrate();
  }

  final FormlyLocalStore _localStore;
  final List<ReminderItem> _reminders = [];
  NotificationPreferences _preferences = const NotificationPreferences();

  List<ReminderItem> get reminders {
    final sorted = List<ReminderItem>.of(_reminders)
      ..sort((a, b) {
        if (a.completed != b.completed) {
          return a.completed ? 1 : -1;
        }
        return a.dueDate.compareTo(b.dueDate);
      });
    return List.unmodifiable(sorted);
  }

  int get upcomingCount =>
      _reminders.where((r) => r.enabled && !r.completed).length;

  NotificationPreferences get preferences => _preferences;

  void _hydrate() {
    final rawReminders = _localStore.readRemindersJson();
    if (rawReminders == null) {
      _reminders.addAll(_buildSeedReminders());
    } else if (rawReminders.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawReminders);
        if (decoded is List<Object?>) {
          for (final item in decoded) {
            if (item is Map<Object?, Object?>) {
              final parsed = ReminderItem.fromJson(item);
              if (parsed != null) _reminders.add(parsed);
            }
          }
        }
      } on FormatException {
        _reminders.addAll(_buildSeedReminders());
      }
    }

    final rawPrefs = _localStore.readNotificationPrefsJson();
    if (rawPrefs != null && rawPrefs.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPrefs);
        if (decoded is Map<Object?, Object?>) {
          _preferences = NotificationPreferences.fromJson(decoded);
        }
      } on FormatException {
        _preferences = const NotificationPreferences();
      }
    }
  }

  static List<ReminderItem> _buildSeedReminders() {
    final now = DateTime.now();
    return [
      ReminderItem(
        id: 'rem-passport',
        title: 'Check passport renewal deadline',
        type: ReminderType.deadline,
        dueDate: now.add(const Duration(days: 5)),
        note: 'Confirm appointment slot before upcoming travel window.',
        guideId: 'guide-passport',
      ),
      ReminderItem(
        id: 'rem-bank-checklist',
        title: 'Finish Bank Account KYC checklist',
        type: ReminderType.checklist,
        dueDate: now.add(const Duration(days: 2)),
        note: 'Gather utility bill and nominee details.',
        guideId: 'guide-bank',
      ),
    ];
  }

  void _persistReminders() {
    final payload = jsonEncode(
      _reminders.map((item) => item.toJson()).toList(growable: false),
    );
    unawaited(_localStore.writeRemindersJson(payload));
  }

  void _persistPreferences() {
    unawaited(
      _localStore.writeNotificationPrefsJson(
        jsonEncode(_preferences.toJson()),
      ),
    );
  }

  ReminderItem addReminder({
    required String title,
    required ReminderType type,
    required DateTime dueDate,
    String note = '',
    String? guideId,
  }) {
    final item = ReminderItem(
      id: 'rem-${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      type: type,
      dueDate: dueDate,
      note: note.trim(),
      guideId: guideId,
    );
    _reminders.insert(0, item);
    _persistReminders();
    notifyListeners();
    return item;
  }

  void toggleEnabled(String id) {
    final index = _reminders.indexWhere((item) => item.id == id);
    if (index < 0) return;
    _reminders[index] = _reminders[index].copyWith(
      enabled: !_reminders[index].enabled,
    );
    _persistReminders();
    notifyListeners();
  }

  void toggleCompleted(String id) {
    final index = _reminders.indexWhere((item) => item.id == id);
    if (index < 0) return;
    _reminders[index] = _reminders[index].copyWith(
      completed: !_reminders[index].completed,
    );
    _persistReminders();
    notifyListeners();
  }

  void deleteReminder(String id) {
    _reminders.removeWhere((item) => item.id == id);
    _persistReminders();
    notifyListeners();
  }

  void updatePreferences(NotificationPreferences updated) {
    _preferences = updated;
    _persistPreferences();
    notifyListeners();
  }
}
