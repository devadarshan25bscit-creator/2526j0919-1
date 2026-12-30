import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/reminders/domain/reminder_models.dart';
import 'package:formly/features/reminders/presentation/widgets/add_reminder_sheet.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/empty_state_view.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Optional reminders and notification preferences screen.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  String _dueLabel(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff < 0) return 'Overdue';
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    return 'In $diff days';
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).remindersController;
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      title: 'Reminders',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddReminderSheet(context: context),
        icon: const Icon(Icons.add_alert_outlined),
        label: const Text('Add Reminder'),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final items = controller.reminders;
          final prefs = controller.preferences;

          return ListView(
            padding: const EdgeInsets.only(
              top: AppSpacing.md,
              bottom: 96,
            ),
            children: [
              // Notification Preferences Card
              const AppSectionHeader(
                title: 'Notification preferences',
                subtitle: 'All reminders are optional and stored on device',
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const AppIconBadge(
                        icon: Icons.notifications_outlined,
                        size: 38,
                        iconSize: 18,
                        borderRadius: AppSpacing.radiusSm,
                      ),
                      title: Text(
                        'Enable reminders',
                        style: textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        'Master toggle for optional Formly alerts',
                        style: textTheme.bodySmall,
                      ),
                      value: prefs.remindersEnabled,
                      onChanged: (value) => controller.updatePreferences(
                        prefs.copyWith(remindersEnabled: value),
                      ),
                    ),
                    Divider(color: palette.border),
                    SwitchListTile(
                      title: const Text('Deadline reminders'),
                      subtitle: const Text('Upcoming submission cutoffs'),
                      value: prefs.remindersEnabled && prefs.deadlineAlerts,
                      onChanged: prefs.remindersEnabled
                          ? (value) => controller.updatePreferences(
                              prefs.copyWith(deadlineAlerts: value),
                            )
                          : null,
                    ),
                    Divider(color: palette.border),
                    SwitchListTile(
                      title: const Text('Incomplete checklist alerts'),
                      subtitle: const Text('Nudges for missing documents'),
                      value: prefs.remindersEnabled && prefs.checklistAlerts,
                      onChanged: prefs.remindersEnabled
                          ? (value) => controller.updatePreferences(
                              prefs.copyWith(checklistAlerts: value),
                            )
                          : null,
                    ),
                    Divider(color: palette.border),
                    SwitchListTile(
                      title: const Text('Saved application tasks'),
                      subtitle: const Text('Follow-ups for saved guides'),
                      value: prefs.remindersEnabled && prefs.savedTaskAlerts,
                      onChanged: prefs.remindersEnabled
                          ? (value) => controller.updatePreferences(
                              prefs.copyWith(savedTaskAlerts: value),
                            )
                          : null,
                    ),
                    Divider(color: palette.border),
                    SwitchListTile(
                      title: const Text('Quiet hours'),
                      subtitle: const Text('Pause reminders between 9 PM – 8 AM'),
                      value: prefs.remindersEnabled && prefs.quietHoursEnabled,
                      onChanged: prefs.remindersEnabled
                          ? (value) => controller.updatePreferences(
                              prefs.copyWith(quietHoursEnabled: value),
                            )
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.xs,
                        AppSpacing.md,
                        AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Default deadline lead time',
                            style: textTheme.labelLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              for (final lead in ReminderLeadTime.values)
                                ChoiceChip(
                                  label: Text(lead.label),
                                  selected: prefs.leadTime == lead,
                                  onSelected: prefs.remindersEnabled
                                      ? (_) => controller.updatePreferences(
                                          prefs.copyWith(leadTime: lead),
                                        )
                                      : null,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Active & Completed Reminders List
              AppSectionHeader(
                title: 'Your reminders',
                subtitle: '${controller.upcomingCount} upcoming',
              ),
              const SizedBox(height: AppSpacing.sm),
              if (items.isEmpty)
                EmptyStateView(
                  icon: Icons.notifications_none_rounded,
                  title: 'No reminders scheduled',
                  message:
                      'Add optional reminders for deadlines, missing documents, or saved tasks.',
                  actionLabel: 'Add Reminder',
                  onAction: () => showAddReminderSheet(context: context),
                )
              else
                for (var i = 0; i < items.length; i++) ...[
                  _ReminderCard(
                    item: items[i],
                    dueLabel: _dueLabel(items[i].dueDate),
                    onToggleComplete: () =>
                        controller.toggleCompleted(items[i].id),
                    onToggleEnabled: () =>
                        controller.toggleEnabled(items[i].id),
                    onDelete: () => controller.deleteReminder(items[i].id),
                  ),
                  if (i < items.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.item,
    required this.dueLabel,
    required this.onToggleComplete,
    required this.onToggleEnabled,
    required this.onDelete,
  });

  final ReminderItem item;
  final String dueLabel;
  final VoidCallback onToggleComplete;
  final VoidCallback onToggleEnabled;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final tone = item.type.toneFor(palette);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: onToggleComplete,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    item.completed
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: item.completed
                        ? palette.success.foreground
                        : palette.textTertiary,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Expanded(
                child: Text(
                  item.title,
                  style: textTheme.titleSmall?.copyWith(
                    decoration: item.completed
                        ? TextDecoration.lineThrough
                        : null,
                    color: item.completed ? palette.textTertiary : null,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Switch(
                value: item.enabled && !item.completed,
                onChanged: item.completed ? null : (_) => onToggleEnabled(),
              ),
            ],
          ),
          if (item.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Padding(
              padding: const EdgeInsets.only(left: 34),
              child: Text(item.note, style: textTheme.bodySmall),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const SizedBox(width: 34),
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: 4,
                  children: [
                    StatusBadge(
                      label: item.type.label,
                      color: tone.foreground,
                      backgroundColor: tone.background,
                      icon: item.type.icon,
                    ),
                    StatusBadge(
                      label: item.completed ? 'Done' : dueLabel,
                      color: item.completed
                          ? palette.success.foreground
                          : palette.neutral.foreground,
                      backgroundColor: item.completed
                          ? palette.success.background
                          : palette.neutral.background,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete reminder',
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: palette.textTertiary,
                ),
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
