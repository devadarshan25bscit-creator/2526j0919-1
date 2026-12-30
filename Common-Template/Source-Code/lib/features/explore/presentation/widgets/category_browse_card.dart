import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_shadows.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Rich vertical card showcasing a [GuideCategory] with icon badge,
/// short description, guide count pill, and active filter state.
class CategoryBrowseCard extends StatelessWidget {
  const CategoryBrowseCard({
    super.key,
    required this.category,
    required this.guideCount,
    required this.selected,
    required this.onTap,
  });

  final GuideCategory category;
  final int guideCount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final palette = FormlyPalette.of(context);
    final tone = category.toneFor(palette, isDark: isDark);
    final radius = BorderRadius.circular(AppSpacing.radiusLg);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? tone.background : colorScheme.surface,
        borderRadius: radius,
        border: Border.all(
          color: selected ? tone.foreground : palette.border,
          width: selected ? 1.6 : 1,
        ),
        boxShadow: selected ? null : AppShadows.card(theme.brightness),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppIconBadge(
                      icon: category.icon,
                      color: selected ? colorScheme.onPrimary : tone.foreground,
                      backgroundColor: selected
                          ? tone.foreground
                          : tone.background,
                      iconSize: AppSpacing.iconMd + 2,
                    ),
                    const Spacer(),
                    StatusBadge(
                      label: '$guideCount',
                      color: tone.foreground,
                      backgroundColor: selected
                          ? colorScheme.surface.withValues(alpha: 0.72)
                          : tone.background,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  category.label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: selected ? tone.foreground : colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  category.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: selected
                        ? tone.foreground.withValues(alpha: 0.85)
                        : palette.textTertiary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
