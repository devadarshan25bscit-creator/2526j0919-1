import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Rich horizontal carousel card highlighting a featured Formly guide.
class FeaturedGuideCard extends StatelessWidget {
  const FeaturedGuideCard({
    super.key,
    required this.guide,
    required this.onTap,
  });

  final FormGuide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final tone = guide.category.toneFor(
      palette,
      isDark: Theme.of(context).brightness == Brightness.dark,
    );

    return SizedBox(
      width: 248,
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppIconBadge(
                  icon: guide.category.icon,
                  color: tone.foreground,
                  backgroundColor: tone.background,
                  size: 40,
                ),
                const Spacer(),
                StatusBadge(
                  label: '${guide.readMinutes} min',
                  color: colorScheme.primary,
                  backgroundColor: colorScheme.primaryContainer,
                  icon: Icons.schedule_rounded,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Text(
              guide.title,
              style: textTheme.titleMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xxs + 1),
            Flexible(
              child: Text(
                guide.subtitle,
                style: textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: Text(
                    guide.category.label,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  guide.difficulty,
                  style: textTheme.labelSmall?.copyWith(
                    color: palette.textTertiary,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: colorScheme.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
