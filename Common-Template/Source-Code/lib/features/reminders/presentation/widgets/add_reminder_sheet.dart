import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/utils/validators.dart';
import 'package:formly/features/reminders/domain/reminder_models.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/app_text_field.dart';

/// Opens a rounded bottom sheet to create a new optional reminder.
Future<void> showAddReminderSheet({
  required BuildContext context,
  String? initialTitle,
  ReminderType initialType = ReminderType.deadline,
  String? guideId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return _AddReminderForm(
        initialTitle: initialTitle,
        initialType: initialType,
        guideId: guideId,
      );
    },
  );
}

class _AddReminderForm extends StatefulWidget {
  const _AddReminderForm({
    this.initialTitle,
    required this.initialType,
    this.guideId,
  });

  final String? initialTitle;
  final ReminderType initialType;
  final String? guideId;

  @override
  State<_AddReminderForm> createState() => _AddReminderFormState();
}

class _AddReminderFormState extends State<_AddReminderForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  final TextEditingController _noteController = TextEditingController();
  late ReminderType _type;
  int _daysAhead = 3;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _type = widget.initialType;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final controller = AppScope.of(context).remindersController;
    controller.addReminder(
      title: _titleController.text,
      type: _type,
      dueDate: DateTime.now().add(Duration(days: _daysAhead)),
      note: _noteController.text,
      guideId: widget.guideId,
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reminder saved locally')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg + bottomInset,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppSectionHeader(
                title: 'Add reminder',
                subtitle: 'Optional alerts saved locally on your device',
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Reminder title',
                hintText: 'e.g. Submit scholarship application',
                controller: _titleController,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    Validators.minLength(value, 3, fieldName: 'Title'),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Reminder type', style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final type in ReminderType.values)
                    ChoiceChip(
                      avatar: Icon(type.icon, size: 16),
                      label: Text(type.label),
                      selected: _type == type,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Remind me in', style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final days in const [1, 3, 7, 14])
                    ChoiceChip(
                      label: Text(days == 1 ? 'Tomorrow' : '$days days'),
                      selected: _daysAhead == days,
                      onSelected: (_) => setState(() => _daysAhead = days),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Note (optional)',
                hintText: 'Add a quick detail to remember',
                controller: _noteController,
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Save Reminder',
                icon: Icons.notifications_active_outlined,
                expand: true,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
