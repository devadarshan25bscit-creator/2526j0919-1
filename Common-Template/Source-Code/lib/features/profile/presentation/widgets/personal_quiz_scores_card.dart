import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';
import 'package:formly/features/quiz/presentation/controllers/quiz_controller.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_section_header.dart';

/// Displays quiz score summaries, topic-level best scores, and recent attempts.
class PersonalQuizScoresSection extends StatelessWidget {
  const PersonalQuizScoresSection({
    super.key,
    required this.quiz,
    required this.onStartTopic,
    required this.onOpenQuizHub,
  });

  final QuizController quiz;
  final ValueChanged<QuizTopic> onStartTopic;
  final VoidCallback onOpenQuizHub;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final recent = quiz.recentAttempts.take(3).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Quiz scores',
          subtitle: quiz.totalAttempts == 0
              ? 'Complete a quiz to track your best scores'
              : '${quiz.totalAttempts} ${quiz.totalAttempts == 1 ? 'attempt' : 'attempts'} • ${quiz.averageAccuracyPercent.round()}% average',
          trailing: TextButton(
            onPressed: onOpenQuizHub,
            child: const Text('Quiz Hub'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _QuizMetricPill(
                      label: 'Attempts',
                      value: '${quiz.totalAttempts}',
                      color: palette.info.foreground,
                      background: palette.info.background,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  Expanded(
                    child: _QuizMetricPill(
                      label: 'Avg score',
                      value: quiz.totalAttempts == 0
                          ? '--'
                          : '${quiz.averageAccuracyPercent.round()}%',
                      color: Theme.of(context).colorScheme.primary,
                      background:
                          Theme.of(context).colorScheme.primaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  Expanded(
                    child: _QuizMetricPill(
                      label: 'Mastered',
                      value:
                          '${quiz.masteredTopicsCount}/${QuizTopic.values.length}',
                      color: palette.success.foreground,
                      background: palette.success.background,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < QuizTopic.values.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                _TopicBestRow(
                  topic: QuizTopic.values[i],
                  best: quiz.bestScoreFor(QuizTopic.values[i]),
                  total: quiz.questionCountFor(QuizTopic.values[i]),
                  tone: QuizTopic.values[i].toneFor(palette, isDark: isDark),
                  onTap: () => onStartTopic(QuizTopic.values[i]),
                ),
              ],
              if (recent.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Divider(color: palette.border, height: 1),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Recent attempts',
                  style: textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final attempt in recent)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            attempt.topicLabel,
                            style: textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          _formatAttemptDate(attempt.completedAt),
                          style: textTheme.labelSmall?.copyWith(
                            color: palette.textTertiary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs + 2,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: attempt.accuracyPercent >= 75
                                ? palette.success.background
                                : palette.warning.background,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                          child: Text(
                            '${attempt.score}/${attempt.total}',
                            style: textTheme.labelSmall?.copyWith(
                              color: attempt.accuracyPercent >= 75
                                  ? palette.success.foreground
                                  : palette.warning.foreground,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static String _formatAttemptDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

class _QuizMetricPill extends StatelessWidget {
  const _QuizMetricPill({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
  });

  final String label;
  final String value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TopicBestRow extends StatelessWidget {
  const _TopicBestRow({
    required this.topic,
    required this.best,
    required this.total,
    required this.tone,
    required this.onTap,
  });

  final QuizTopic topic;
  final int best;
  final int total;
  final SemanticTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);
    final ratio = total <= 0 ? 0.0 : (best / total).clamp(0.0, 1.0);

    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            AppIconBadge(
              icon: topic.icon,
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          topic.label,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        best == 0 ? 'Not tried' : 'Best $best/$total',
                        style: textTheme.labelSmall?.copyWith(
                          color: best == 0
                              ? palette.textTertiary
                              : tone.foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        tone.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.chevron_right_rounded, color: palette.textTertiary),
          ],
        ),
      ),
    );
  }
}
