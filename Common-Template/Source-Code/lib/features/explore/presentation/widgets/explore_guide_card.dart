import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Clean, scannable card for guides displayed on the Explore screen.
class ExploreGuideCard extends StatelessWidget {
  const ExploreGuideCard({
    super.key,
    required this.guide,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSaved,
    this.highlightTag,
    this.compact = false,
  });

  final FormGuide guide;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;
  final String? highlightTag;
  final bool compact;

  String _publishedLabel(int daysAgo) {
    if (daysAgo <= 0) return 'Today';
    if (daysAgo == 1) return '1d ago';
    return '${daysAgo}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final palette = FormlyPalette.of(context);
    final tone = guide.category.toneFor(palette, isDark: isDark);

    return AppCard(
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
                size: 42,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.title,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${guide.readMinutes} min • ${guide.difficulty} • ${_publishedLabel(guide.publishedDaysAgo)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isSaved ? 'Remove bookmark' : 'Save guide',
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: isSaved ? colorScheme.primary : palette.textTertiary,
                ),
                onPressed: onToggleSaved,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          Text(
            guide.subtitle,
            style: theme.textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (compact) const Spacer() else const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: 4,
            children: [
              StatusBadge(
                label: guide.category.label,
                color: tone.foreground,
                backgroundColor: tone.background,
                icon: guide.category.icon,
              ),
              if (highlightTag != null)
                StatusBadge(
                  label: highlightTag!,
                  color: colorScheme.primary,
                  backgroundColor: colorScheme.primaryContainer,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
