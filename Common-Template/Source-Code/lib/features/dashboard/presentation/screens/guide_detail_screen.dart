import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Clean, readable detail view explaining a [FormGuide] in plain language.
class GuideDetailScreen extends StatelessWidget {
  const GuideDetailScreen({
    super.key,
    required this.guide,
  });

  final FormGuide guide;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final tone = guide.category.toneFor(
      palette,
      isDark: Theme.of(context).brightness == Brightness.dark,
    );

    final dashboard = AppScope.of(context).dashboardController;

    return ListenableBuilder(
      listenable: dashboard,
      builder: (context, _) {
        final saved = dashboard.isSaved(guide.id);
        return AppScaffold(
          title: 'Guide',
          actions: [
            IconButton(
              tooltip: saved ? 'Remove bookmark' : 'Save guide',
              icon: Icon(
                saved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                color: saved ? colorScheme.primary : null,
              ),
              onPressed: () => dashboard.toggleSaved(guide.id),
            ),
          ],
          body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        children: [
          AppCard(
            variant: AppCardVariant.gradient,
            borderRadius: AppSpacing.radiusXl,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIconBadge(
                  icon: guide.category.icon,
                  color: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  size: 48,
                  iconSize: AppSpacing.iconLg,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  guide.title,
                  style: textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  guide.subtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    StatusBadge(
                      label: guide.category.label,
                      color: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                    ),
                    StatusBadge(
                      label: '${guide.readMinutes} min read',
                      color: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      icon: Icons.schedule_rounded,
                    ),
                    StatusBadge(
                      label: guide.difficulty,
                      color: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const AppSectionHeader(
            title: 'What to keep ready',
            subtitle: 'Gather these items before filling out the form',
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              children: [
                for (var i = 0; i < guide.checklist.length; i++) ...[
                  if (i > 0) ...[
                    const SizedBox(height: AppSpacing.xs + 2),
                    Divider(color: palette.border),
                    const SizedBox(height: AppSpacing.xs + 2),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: tone.foreground,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          guide.checklist[i],
                          style: textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const AppSectionHeader(
            title: 'Key steps',
            subtitle: 'Follow these tips to complete it accurately',
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < guide.keySteps.length; i++) ...[
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      guide.keySteps[i],
                      style: textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
        );
      },
    );
  }
}
