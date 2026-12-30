import 'package:flutter/material.dart';
import 'package:formly/core/theme/formly_palette.dart';

/// Categories of optional Formly reminders.
enum ReminderType {
  deadline('Deadline', Icons.event_available_outlined),
  checklist('Incomplete checklist', Icons.checklist_rounded),
  task('Saved task', Icons.task_alt_rounded);

  const ReminderType(this.label, this.icon);

  final String label;
  final IconData icon;

  SemanticTone toneFor(FormlyPalette palette) {
    return switch (this) {
      ReminderType.deadline => palette.warning,
      ReminderType.checklist => palette.info,
      ReminderType.task => palette.success,
    };
  }
}

/// Lead-time preference before a scheduled deadline reminder.
enum ReminderLeadTime {
  sameDay('On the day'),
  oneDay('1 day before'),
  threeDays('3 days before'),
  oneWeek('1 week before');

  const ReminderLeadTime(this.label);

  final String label;
}

/// Immutable user-configured reminder persisted locally.
class ReminderItem {
  const ReminderItem({
    required this.id,
    required this.title,
    required this.type,
    required this.dueDate,
    this.note = '',
    this.guideId,
    this.enabled = true,
    this.completed = false,
  });

  final String id;
  final String title;
  final ReminderType type;
  final DateTime dueDate;
  final String note;
  final String? guideId;
  final bool enabled;
  final bool completed;

  ReminderItem copyWith({
    String? title,
    ReminderType? type,
    DateTime? dueDate,
    String? note,
    bool? enabled,
    bool? completed,
  }) {
    return ReminderItem(
      id: id,
      title: title ?? this.title,
      type: type ?? this.type,
      dueDate: dueDate ?? this.dueDate,
      note: note ?? this.note,
      guideId: guideId,
      enabled: enabled ?? this.enabled,
      completed: completed ?? this.completed,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'type': type.name,
    'dueDate': dueDate.millisecondsSinceEpoch,
    'note': note,
    'guideId': guideId,
    'enabled': enabled,
    'completed': completed,
  };

  static ReminderItem? fromJson(Map<Object?, Object?> json) {
    final id = json['id'];
    final title = json['title'];
    final typeName = json['type'];
    final dueMillis = json['dueDate'];
    if (id is! String ||
        title is! String ||
        typeName is! String ||
        dueMillis is! int) {
      return null;
    }
    final typeMatch = ReminderType.values.where((t) => t.name == typeName);
    if (typeMatch.isEmpty) return null;

    return ReminderItem(
      id: id,
      title: title,
      type: typeMatch.first,
      dueDate: DateTime.fromMillisecondsSinceEpoch(dueMillis),
      note: json['note'] is String ? json['note']! as String : '',
      guideId: json['guideId'] is String ? json['guideId']! as String : null,
      enabled: json['enabled'] is bool ? json['enabled']! as bool : true,
      completed: json['completed'] is bool ? json['completed']! as bool : false,
    );
  }
}

/// Optional notification preferences controlling which reminders are active.
class NotificationPreferences {
  const NotificationPreferences({
    this.remindersEnabled = true,
    this.deadlineAlerts = true,
    this.checklistAlerts = true,
    this.savedTaskAlerts = true,
    this.quietHoursEnabled = false,
    this.leadTime = ReminderLeadTime.oneDay,
  });

  final bool remindersEnabled;
  final bool deadlineAlerts;
  final bool checklistAlerts;
  final bool savedTaskAlerts;
  final bool quietHoursEnabled;
  final ReminderLeadTime leadTime;

  NotificationPreferences copyWith({
    bool? remindersEnabled,
    bool? deadlineAlerts,
    bool? checklistAlerts,
    bool? savedTaskAlerts,
    bool? quietHoursEnabled,
    ReminderLeadTime? leadTime,
  }) {
    return NotificationPreferences(
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      deadlineAlerts: deadlineAlerts ?? this.deadlineAlerts,
      checklistAlerts: checklistAlerts ?? this.checklistAlerts,
      savedTaskAlerts: savedTaskAlerts ?? this.savedTaskAlerts,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      leadTime: leadTime ?? this.leadTime,
    );
  }

  Map<String, Object?> toJson() => {
    'remindersEnabled': remindersEnabled,
    'deadlineAlerts': deadlineAlerts,
    'checklistAlerts': checklistAlerts,
    'savedTaskAlerts': savedTaskAlerts,
    'quietHoursEnabled': quietHoursEnabled,
    'leadTime': leadTime.name,
  };

  static NotificationPreferences fromJson(Map<Object?, Object?> json) {
    final leadName = json['leadTime'];
    final leadMatch = ReminderLeadTime.values.where(
      (item) => item.name == leadName,
    );
    return NotificationPreferences(
      remindersEnabled: json['remindersEnabled'] is bool
          ? json['remindersEnabled']! as bool
          : true,
      deadlineAlerts: json['deadlineAlerts'] is bool
          ? json['deadlineAlerts']! as bool
          : true,
      checklistAlerts: json['checklistAlerts'] is bool
          ? json['checklistAlerts']! as bool
          : true,
      savedTaskAlerts: json['savedTaskAlerts'] is bool
          ? json['savedTaskAlerts']! as bool
          : true,
      quietHoursEnabled: json['quietHoursEnabled'] is bool
          ? json['quietHoursEnabled']! as bool
          : false,
      leadTime: leadMatch.isNotEmpty
          ? leadMatch.first
          : ReminderLeadTime.oneDay,
    );
  }
}
