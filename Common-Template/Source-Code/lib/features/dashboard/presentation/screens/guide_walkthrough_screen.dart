import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_typography.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Interactive step-by-step application walkthrough showing live progress,
/// completed steps, next actions, and plain-English explanations.
class GuideWalkthroughScreen extends StatelessWidget {
  const GuideWalkthroughScreen({
    super.key,
    required this.guide,
  });

  final FormGuide guide;

  String _explanationFor(int index, int total) {
    if (index == 0) {
      return 'Starting with accurate baseline information prevents mismatches '
          'and saves time during verification later in the process.';
    }
    if (index == total - 1) {
      return 'Keeping your final confirmation and reference details makes it '
          'easy to track status, prove submission, or follow up if needed.';
    }
    return 'Review each entry against your official documents before moving '
        'forward—small typos are the most common reason forms get delayed.';
  }

  @override
  Widget build(BuildContext context) {
    final progressController = AppScope.of(context).guideProgressController;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final palette = FormlyPalette.of(context);
    final textTheme = theme.textTheme;
    final steps = guide.keySteps;

    return ListenableBuilder(
      listenable: progressController,
      builder: (context, _) {
        final total = steps.length;
        final completedCount = progressController.completedCount(guide.id);
        final fraction = progressController.progressFor(guide.id, total);
        final percent = (fraction * 100).round();
        final allDone = progressController.isGuideCompleted(guide.id, total);
        final currentIndex = progressController.currentStepFor(guide.id, total);
        final stepDone = progressController.isStepCompleted(
          guide.id,
          currentIndex,
        );
        final nextIndex = progressController.nextPendingStep(guide.id, total);

        return AppScaffold(
          title: 'Step-by-Step Guide',
          actions: [
            if (completedCount > 0)
              TextButton(
                onPressed: () => progressController.resetGuide(guide.id),
                child: const Text('Reset'),
              ),
          ],
          body: ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              // Branded live progress banner
              AppCard(
                variant: AppCardVariant.gradient,
                borderRadius: AppSpacing.radiusXl,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            guide.title,
                            style: textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xxs + 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                          child: Text(
                            '$percent%',
                            style: textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                              fontFeatures: AppTypography.tabularNumbers,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '$completedCount of $total steps completed',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.22),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Horizontal numbered stepper timeline
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < total; i++) ...[
                      if (i > 0)
                        Container(
                          width: 24,
                          height: 2,
                          color: progressController.isStepCompleted(guide.id, i - 1)
                              ? palette.success.foreground
                              : palette.border,
                        ),
                      _StepPillNode(
                        index: i,
                        isCompleted: progressController.isStepCompleted(
                          guide.id,
                          i,
                        ),
                        isActive: !allDone && i == currentIndex,
                        onTap: () => progressController.setCurrentStep(
                          guide.id,
                          i,
                          total,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              if (allDone) ...[
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      AppIconBadge(
                        icon: Icons.verified_rounded,
                        color: palette.success.foreground,
                        backgroundColor: palette.success.background,
                        size: 68,
                        iconSize: 34,
                        borderRadius: AppSpacing.radiusLg,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'All steps completed!',
                        style: textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'You worked through every step in "${guide.title}". '
                        'Review your official portal links before submitting.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: 'Back to Guide',
                        icon: Icons.check_rounded,
                        expand: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppButton(
                        label: 'Restart Steps',
                        variant: AppButtonVariant.text,
                        icon: Icons.refresh_rounded,
                        expand: true,
                        onPressed: () =>
                            progressController.resetGuide(guide.id),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Focused active step card with clear explanation
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.03, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: AppCard(
                    key: ValueKey('step-$currentIndex'),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusBadge(
                              label: 'STEP ${currentIndex + 1} OF $total',
                              color: colorScheme.primary,
                              backgroundColor: colorScheme.primaryContainer,
                            ),
                            const Spacer(),
                            if (stepDone)
                              StatusBadge(
                                label: 'Completed',
                                color: palette.success.foreground,
                                backgroundColor: palette.success.background,
                                icon: Icons.check_circle_rounded,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          steps[currentIndex],
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: palette.surfaceMuted,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                            border: Border.all(color: palette.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.lightbulb_outline_rounded,
                                size: 20,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Why this matters',
                                      style: textTheme.labelLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _explanationFor(currentIndex, total),
                                      style: textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Next action preview
                if (currentIndex < total - 1 || !stepDone)
                  AppCard(
                    variant: AppCardVariant.tonal,
                    child: Row(
                      children: [
                        AppIconBadge(
                          icon: Icons.arrow_forward_rounded,
                          color: colorScheme.secondary,
                          backgroundColor: colorScheme.secondaryContainer,
                          size: 36,
                          iconSize: 18,
                          borderRadius: AppSpacing.radiusSm,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Next action',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.secondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                nextIndex != currentIndex &&
                                        !progressController.isStepCompleted(
                                          guide.id,
                                          nextIndex,
                                        )
                                    ? steps[nextIndex]
                                    : (currentIndex + 1 < total
                                          ? steps[currentIndex + 1]
                                          : 'Mark this final step done to finish your guide.'),
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),

                // Primary navigation actions
                Row(
                  children: [
                    if (currentIndex > 0) ...[
                      AppButton(
                        label: 'Previous',
                        variant: AppButtonVariant.secondary,
                        onPressed: () => progressController.setCurrentStep(
                          guide.id,
                          currentIndex - 1,
                          total,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Expanded(
                      child: AppButton(
                        label: stepDone
                            ? 'Mark Incomplete'
                            : (completedCount == total - 1
                                  ? 'Complete Guide'
                                  : 'Mark Complete & Next'),
                        icon: stepDone
                            ? Icons.undo_rounded
                            : Icons.check_rounded,
                        expand: true,
                        onPressed: () {
                          if (stepDone) {
                            progressController.toggleStep(
                              guide.id,
                              currentIndex,
                            );
                          } else {
                            progressController.completeStepAndAdvance(
                              guide.id,
                              currentIndex,
                              total,
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _StepPillNode extends StatelessWidget {
  const _StepPillNode({
    required this.index,
    required this.isCompleted,
    required this.isActive,
    required this.onTap,
  });

  final int index;
  final bool isCompleted;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final palette = FormlyPalette.of(context);

    final bgColor = isCompleted
        ? palette.success.background
        : (isActive ? colorScheme.primary : colorScheme.surface);
    final borderColor = isCompleted
        ? palette.success.foreground
        : (isActive ? colorScheme.primary : palette.borderStrong);
    final fgColor = isCompleted
        ? palette.success.foreground
        : (isActive ? colorScheme.onPrimary : palette.textTertiary);

    return Material(
      color: bgColor,
      shape: CircleBorder(
        side: BorderSide(
          color: borderColor,
          width: isActive ? 2 : 1.2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Center(
            child: isCompleted
                ? Icon(Icons.check_rounded, size: 18, color: fgColor)
                : Text(
                    '${index + 1}',
                    style: theme.textTheme.labelLarge?.copyWith(color: fgColor),
                  ),
          ),
        ),
      ),
    );
  }
}
