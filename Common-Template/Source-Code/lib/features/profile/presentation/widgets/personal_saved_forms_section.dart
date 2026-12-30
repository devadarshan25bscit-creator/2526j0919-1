import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/forms/domain/form_item.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Displays the user's saved form templates and bookmarked guides on the
/// personal dashboard.
class PersonalSavedFormsSection extends StatelessWidget {
  const PersonalSavedFormsSection({
    super.key,
    required this.savedForms,
    required this.savedGuides,
    required this.onOpenForm,
    required this.onManageForms,
    required this.onCreateForm,
    required this.onOpenGuide,
    required this.onOpenSavedGuides,
  });

  final List<FormItem> savedForms;
  final List<FormGuide> savedGuides;
  final ValueChanged<FormItem> onOpenForm;
  final VoidCallback onManageForms;
  final VoidCallback onCreateForm;
  final ValueChanged<FormGuide> onOpenGuide;
  final VoidCallback onOpenSavedGuides;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);
    final previewForms = savedForms.take(3).toList(growable: false);
    final previewGuides = savedGuides.take(3).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Saved forms',
          subtitle:
              '${savedForms.length} ${savedForms.length == 1 ? 'form' : 'forms'} • ${savedGuides.length} bookmarked ${savedGuides.length == 1 ? 'guide' : 'guides'}',
          trailing: TextButton(
            onPressed: onManageForms,
            child: const Text('View all'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (previewForms.isEmpty)
          AppCard(
            child: Row(
              children: [
                const AppIconBadge(icon: Icons.description_outlined),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('No saved forms yet', style: textTheme.titleSmall),
                      Text(
                        'Create a form draft to track it on your dashboard.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                FilledButton.tonal(
                  onPressed: onCreateForm,
                  child: const Text('New'),
                ),
              ],
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < previewForms.length; i++) ...[
                  if (i > 0) Divider(color: palette.border, height: 1),
                  _SavedFormRow(
                    item: previewForms[i],
                    onTap: () => onOpenForm(previewForms[i]),
                  ),
                ],
              ],
            ),
          ),
        if (previewGuides.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Bookmarked guides',
                  style: textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: onOpenSavedGuides,
                child: const Text('Open Saved'),
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final guide in previewGuides)
                ActionChip(
                  avatar: const Icon(Icons.bookmark_rounded, size: 16),
                  label: Text(
                    guide.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => onOpenGuide(guide),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SavedFormRow extends StatelessWidget {
  const _SavedFormRow({
    required this.item,
    required this.onTap,
  });

  final FormItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);
    final tone = item.status.toneFor(palette);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            AppIconBadge(
              icon: Icons.description_outlined,
              color: tone.foreground,
              backgroundColor: tone.background,
              size: 40,
              borderRadius: AppSpacing.radiusSm,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.fieldCount} fields • ${item.responseCount} responses',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            StatusBadge(
              label: item.status.label,
              icon: item.status.icon,
              color: tone.foreground,
              backgroundColor: tone.background,
            ),
          ],
        ),
      ),
    );
  }
}
