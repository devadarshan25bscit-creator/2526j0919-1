import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/dashboard/presentation/controllers/guide_progress_controller.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_section_header.dart';

/// Displays completed guides and guides currently in progress with quick
/// review/resume actions.
class PersonalGuidesSection extends StatelessWidget {
  const PersonalGuidesSection({
    super.key,
    required this.completedGuides,
    required this.inProgressGuides,
    required this.progressController,
    required this.onOpenGuide,
    required this.onResumeWalkthrough,
    required this.onExploreGuides,
  });

  final List<FormGuide> completedGuides;
  final List<FormGuide> inProgressGuides;
  final GuideProgressController progressController;
  final ValueChanged<FormGuide> onOpenGuide;
  final ValueChanged<FormGuide> onResumeWalkthrough;
  final VoidCallback onExploreGuides;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final hasAny = completedGuides.isNotEmpty || inProgressGuides.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Completed guides',
          subtitle: hasAny
              ? '${completedGuides.length} completed • ${inProgressGuides.length} in progress'
              : 'Finish walkthrough steps to track completion',
          trailing: TextButton(
            onPressed: onExploreGuides,
            child: const Text('Explore'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (!hasAny)
          AppCard(
            child: Row(
              children: [
                AppIconBadge(
                  icon: Icons.task_alt_rounded,
                  color: palette.success.foreground,
                  backgroundColor: palette.success.background,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No completed guides yet',
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Start an interactive guide walkthrough to log your progress here.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                FilledButton.tonal(
                  onPressed: onExploreGuides,
                  child: const Text('Start'),
                ),
              ],
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < completedGuides.length; i++) ...[
                  if (i > 0) Divider(color: palette.border, height: 1),
                  _CompletedGuideRow(
                    guide: completedGuides[i],
                    onTap: () => onOpenGuide(completedGuides[i]),
                  ),
                ],
                if (completedGuides.isNotEmpty && inProgressGuides.isNotEmpty)
                  Divider(color: palette.border, height: 1),
                for (var i = 0; i < inProgressGuides.length; i++) ...[
                  if (i > 0) Divider(color: palette.border, height: 1),
                  _InProgressGuideRow(
                    guide: inProgressGuides[i],
                    completedCount: progressController.completedCount(
                      inProgressGuides[i].id,
                    ),
                    progress: progressController.progressFor(
                      inProgressGuides[i].id,
                      inProgressGuides[i].keySteps.length,
                    ),
                    onTap: () => onResumeWalkthrough(inProgressGuides[i]),
                    accentColor: colorScheme.primary,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _CompletedGuideRow extends StatelessWidget {
  const _CompletedGuideRow({
    required this.guide,
    required this.onTap,
  });

  final FormGuide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            AppIconBadge(
              icon: Icons.check_circle_rounded,
              color: palette.success.foreground,
              backgroundColor: palette.success.background,
              size: 40,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    guide.title,
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${guide.category.label} • All ${guide.keySteps.length} steps done',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.success.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Review',
              style: textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InProgressGuideRow extends StatelessWidget {
  const _InProgressGuideRow({
    required this.guide,
    required this.completedCount,
    required this.progress,
    required this.onTap,
    required this.accentColor,
  });

  final FormGuide guide;
  final int completedCount;
  final double progress;
  final VoidCallback onTap;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final total = guide.keySteps.length;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            AppIconBadge(
              icon: Icons.play_circle_outline_rounded,
              color: accentColor,
              backgroundColor: colorScheme.primaryContainer,
              size: 40,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    guide.title,
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$completedCount of $total steps completed',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Resume',
              style: textTheme.labelMedium?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
