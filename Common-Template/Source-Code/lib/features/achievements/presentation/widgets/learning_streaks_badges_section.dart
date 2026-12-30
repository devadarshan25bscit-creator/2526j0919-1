import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/achievements/domain/achievement_models.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_section_header.dart';

/// Calm, encouraging section presenting learning streaks, milestone progression,
/// achievement badges, and claimable completion rewards.
class LearningStreaksBadgesSection extends StatelessWidget {
  const LearningStreaksBadgesSection({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
    required this.recentDays,
    required this.milestone,
    required this.badges,
    required this.rewards,
    required this.onClaimReward,
  });

  final int currentStreak;
  final int longestStreak;
  final List<DayActivity> recentDays;
  final MilestoneStatus milestone;
  final List<AchievementBadge> badges;
  final List<CompletionReward> rewards;
  final ValueChanged<CompletionReward> onClaimReward;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final earnedCount = badges.where((badge) => badge.earned).length;
    final streakMessage = currentStreak >= 3
        ? 'Great rhythm—steady learning keeps everything clear.'
        : (currentStreak > 0
              ? 'Nice momentum! One small step today keeps it going.'
              : 'No pressure—learn a little whenever you are ready.');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Streaks & milestones',
          subtitle: '$earnedCount of ${badges.length} badges earned • calm progress',
        ),
        const SizedBox(height: AppSpacing.sm),

        // 1. Calm streak & milestone card
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppIconBadge(
                    icon: Icons.local_fire_department_rounded,
                    color: currentStreak > 0
                        ? palette.warning.foreground
                        : palette.neutral.foreground,
                    backgroundColor: currentStreak > 0
                        ? palette.warning.background
                        : palette.neutral.background,
                    iconSize: 22,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentStreak == 1
                              ? '1-day learning streak'
                              : '$currentStreak-day learning streak',
                          style: textTheme.titleSmall,
                        ),
                        Text(
                          streakMessage,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs + 2,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surfaceMuted,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                    child: Text(
                      'Best $longestStreak d',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Last 7 days gentle dot strip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final day in recentDays)
                    _DayDot(day: day),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(color: palette.border, height: 1),
              const SizedBox(height: AppSpacing.sm + 2),

              // Milestone tier bar
              Row(
                children: [
                  Expanded(
                    child: Text(
                      milestone.current.title,
                      style: textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  Text(
                    milestone.next == null
                        ? '${milestone.totalPoints} pts • Top tier'
                        : '${milestone.totalPoints}/${milestone.next!.pointsRequired} pts',
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: 0,
                    end: milestone.progressToNext,
                  ),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 7,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.primary,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(
                milestone.next == null
                    ? milestone.current.message
                    : '${milestone.pointsRemaining} pts to ${milestone.next!.title}',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textTertiary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm + 2),

        // 2. Achievement badges (2-column calm grid using LayoutBuilder)
        Text(
          'Achievement badges',
          style: textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs + 2),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = AppSpacing.sm;
            final cardWidth = (constraints.maxWidth - gap) / 2;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final badge in badges)
                  SizedBox(
                    width: cardWidth,
                    child: _BadgeTile(badge: badge),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm + 2),

        // 3. Completion rewards
        Text(
          'Completion rewards',
          style: textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs + 2),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < rewards.length; i++) ...[
                if (i > 0) Divider(color: palette.border, height: 1),
                _RewardRow(
                  reward: rewards[i],
                  onClaim: () => onClaimReward(rewards[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.day});

  final DayActivity day;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: day.active
                ? colorScheme.primaryContainer
                : palette.surfaceMuted,
            border: Border.all(
              color: day.isToday
                  ? colorScheme.primary
                  : (day.active ? colorScheme.primary : palette.border),
              width: day.isToday ? 1.8 : 1,
            ),
          ),
          child: day.active
              ? Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: colorScheme.primary,
                )
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          day.label,
          style: textTheme.labelSmall?.copyWith(
            color: day.isToday ? colorScheme.primary : palette.textTertiary,
            fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge});

  final AchievementBadge badge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final earned = badge.earned;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: earned
            ? colorScheme.surface
            : palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: earned
              ? palette.success.foreground.withValues(alpha: 0.35)
              : palette.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconBadge(
            icon: badge.icon,
            color: earned
                ? palette.success.foreground
                : palette.neutral.foreground,
            backgroundColor: earned
                ? palette.success.background
                : palette.neutral.background,
            size: 34,
            iconSize: 18,
            borderRadius: AppSpacing.radiusSm,
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge.title,
                  style: textTheme.labelLarge?.copyWith(
                    color: earned
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  badge.requirement,
                  style: textTheme.labelSmall?.copyWith(
                    color: palette.textTertiary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  earned ? 'Earned • +${badge.rewardPoints} pts' : '+${badge.rewardPoints} pts',
                  style: textTheme.labelSmall?.copyWith(
                    color: earned
                        ? palette.success.foreground
                        : palette.textTertiary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({
    required this.reward,
    required this.onClaim,
  });

  final CompletionReward reward;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);
    final tone = reward.unlocked
        ? (reward.claimed ? palette.success : palette.info)
        : palette.neutral;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      child: Row(
        children: [
          AppIconBadge(
            icon: reward.icon,
            color: tone.foreground,
            backgroundColor: tone.background,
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
                  reward.title,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  reward.subtitle,
                  style: textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          if (reward.unlocked && !reward.claimed)
            FilledButton.tonal(
              onPressed: onClaim,
              child: Text('Claim +${reward.points}'),
            )
          else if (reward.claimed)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs + 2,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: palette.success.background,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Text(
                'Claimed',
                style: textTheme.labelSmall?.copyWith(
                  color: palette.success.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            Text(
              '+${reward.points} pts',
              style: textTheme.labelSmall?.copyWith(
                color: palette.textTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
