import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_shadows.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';

/// Selectable popular category card showing icon, name, and guide count.
class CategoryChipCard extends StatelessWidget {
  const CategoryChipCard({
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
    final colorScheme = theme.colorScheme;
    final palette = FormlyPalette.of(context);
    final tone = category.toneFor(
      palette,
      isDark: theme.brightness == Brightness.dark,
    );
    final radius = BorderRadius.circular(AppSpacing.radiusMd);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? colorScheme.primaryContainer : colorScheme.surface,
        borderRadius: radius,
        border: Border.all(
          color: selected ? colorScheme.primary : palette.border,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: selected ? null : AppShadows.card(theme.brightness),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + 2,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIconBadge(
                  icon: category.icon,
                  color: selected ? colorScheme.onPrimary : tone.foreground,
                  backgroundColor:
                      selected ? colorScheme.primary : tone.background,
                  size: 36,
                  iconSize: 18,
                  borderRadius: AppSpacing.radiusSm,
                ),
                const SizedBox(width: AppSpacing.xs + 2),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: selected
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      '$guideCount ${guideCount == 1 ? 'guide' : 'guides'}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? colorScheme.onPrimaryContainer.withValues(
                                alpha: 0.8,
                              )
                            : palette.textTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
