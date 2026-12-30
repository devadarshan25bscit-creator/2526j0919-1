import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/core/utils/validators.dart';
import 'package:formly/features/forms/domain/form_item.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_text_field.dart';

/// Create or edit a [FormItem] with grouped rounded cards and clear validation.
class FormEditorScreen extends StatefulWidget {
  const FormEditorScreen({
    super.key,
    this.existingItem,
  });

  final FormItem? existingItem;

  @override
  State<FormEditorScreen> createState() => _FormEditorScreenState();
}

class _FormEditorScreenState extends State<FormEditorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _fieldCountController;
  late FormStatus _status;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _titleController = TextEditingController(text: item?.title ?? '');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _fieldCountController = TextEditingController(
      text: item != null ? '${item.fieldCount}' : '5',
    );
    _status = item?.status ?? FormStatus.draft;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _fieldCountController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final controller = AppScope.of(context).formsController;
    final fieldCount = int.parse(_fieldCountController.text.trim());

    if (_isEditing) {
      controller.updateForm(
        widget.existingItem!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          fieldCount: fieldCount,
          status: _status,
        ),
      );
    } else {
      controller.createForm(
        title: _titleController.text,
        description: _descriptionController.text,
        fieldCount: fieldCount,
        status: _status,
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);

    return AppScaffold(
      title: _isEditing ? 'Edit Form' : 'New Form',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppIconBadge(
                        icon: Icons.article_outlined,
                        size: 38,
                        iconSize: 18,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Form details', style: textTheme.titleMedium),
                          Text(
                            'Basic information shown on your dashboard',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Title',
                    hintText: 'e.g. Product Feedback Survey',
                    controller: _titleController,
                    prefixIcon: const Icon(Icons.title_rounded),
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        Validators.minLength(value, 3, fieldName: 'Title'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Description',
                    hintText: 'Briefly describe the purpose of this form',
                    controller: _descriptionController,
                    maxLines: 3,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Planned field count',
                    hintText: '5',
                    helperText: 'Total inputs included in this form',
                    controller: _fieldCountController,
                    prefixIcon: const Icon(Icons.format_list_numbered_rounded),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    validator: (value) => Validators.positiveInteger(
                      value,
                      fieldName: 'Field count',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Status', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Choose whether this form is ready to accept responses.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final status in FormStatus.values)
                        Builder(
                          builder: (context) {
                            final tone = status.toneFor(palette);
                            final selected = _status == status;
                            return ChoiceChip(
                              avatar: Icon(
                                status.icon,
                                size: 16,
                                color: selected
                                    ? tone.foreground
                                    : palette.textTertiary,
                              ),
                              label: Text(status.label),
                              selected: selected,
                              selectedColor: tone.background,
                              side: BorderSide(
                                color: selected
                                    ? tone.foreground.withValues(alpha: 0.45)
                                    : palette.border,
                              ),
                              labelStyle: textTheme.labelMedium?.copyWith(
                                color: selected
                                    ? tone.foreground
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                              onSelected: (_) =>
                                  setState(() => _status = status),
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: _isEditing ? 'Save Changes' : 'Create Form',
              icon: Icons.check_rounded,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
