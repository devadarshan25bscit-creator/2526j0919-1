import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Compact rounded row representing a recently viewed Formly guide.
class RecentGuideTile extends StatelessWidget {
  const RecentGuideTile({
    super.key,
    required this.guide,
    required this.onTap,
  });

  final FormGuide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);
    final tone = guide.category.toneFor(
      palette,
      isDark: Theme.of(context).brightness == Brightness.dark,
    );

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      child: Row(
        children: [
          AppIconBadge(
            icon: guide.category.icon,
            color: tone.foreground,
            backgroundColor: tone.background,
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
                const SizedBox(height: 3),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(
                      label: guide.category.label,
                      color: tone.foreground,
                      backgroundColor: tone.background,
                    ),
                    Text(
                      guide.lastViewedAt == null
                          ? '${guide.readMinutes} min read'
                          : 'Viewed ${_relativeTime(guide.lastViewedAt!)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(
            Icons.chevron_right_rounded,
            color: palette.textTertiary,
          ),
        ],
      ),
    );
  }

  String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
