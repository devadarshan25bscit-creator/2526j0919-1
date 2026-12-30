import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/features/auth/domain/auth_user.dart';
import 'package:formly/features/forms/presentation/widgets/summary_stat_tile.dart';
import 'package:formly/shared/widgets/app_card.dart';

/// Indigo-to-blue gradient greeting banner with dynamic time-of-day copy
/// and live workspace stats.
class DashboardGreetingBanner extends StatelessWidget {
  const DashboardGreetingBanner({
    super.key,
    required this.user,
    required this.guideCount,
    required this.recentCount,
    required this.formCount,
  });

  final AuthUser? user;
  final int guideCount;
  final int recentCount;
  final int formCount;

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final greeting = _timeGreeting();
    final name = user?.firstName ?? 'there';

    return AppCard(
      variant: AppCardVariant.gradient,
      borderRadius: AppSpacing.radiusXl,
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$greeting, $name',
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Find clear step-by-step guides to understand any form.',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    if (user?.isGuest ?? false) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                        child: Text(
                          'Guest session',
                          style: textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: AppSpacing.iconMd,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: SummaryStatTile(
                  label: 'Guides',
                  value: '$guideCount',
                  icon: Icons.menu_book_outlined,
                ),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Expanded(
                child: SummaryStatTile(
                  label: 'Recent',
                  value: '$recentCount',
                  icon: Icons.history_rounded,
                ),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Expanded(
                child: SummaryStatTile(
                  label: 'My forms',
                  value: '$formCount',
                  icon: Icons.description_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
