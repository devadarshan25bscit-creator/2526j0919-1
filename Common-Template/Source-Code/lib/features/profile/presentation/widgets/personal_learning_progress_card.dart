import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/shared/widgets/app_card.dart';

/// Aggregated personal learning metrics computed across guides, steps,
/// checklists, saved items, and quizzes.
class LearningProgressSnapshot {
  const LearningProgressSnapshot({
    required this.completedGuides,
    required this.totalGuides,
    required this.inProgressGuides,
    required this.completedSteps,
    required this.totalSteps,
    required this.readyDocuments,
    required this.applicableDocuments,
    required this.masteredQuizTopics,
    required this.totalQuizTopics,
  });

  final int completedGuides;
  final int totalGuides;
  final int inProgressGuides;
  final int completedSteps;
  final int totalSteps;
  final int readyDocuments;
  final int applicableDocuments;
  final int masteredQuizTopics;
  final int totalQuizTopics;

  double get guideRatio =>
      totalGuides <= 0 ? 0 : (completedGuides / totalGuides).clamp(0.0, 1.0);

  double get stepRatio =>
      totalSteps <= 0 ? 0 : (completedSteps / totalSteps).clamp(0.0, 1.0);

  double get quizRatio => totalQuizTopics <= 0
      ? 0
      : (masteredQuizTopics / totalQuizTopics).clamp(0.0, 1.0);

  double get documentRatio => applicableDocuments <= 0
      ? 0
      : (readyDocuments / applicableDocuments).clamp(0.0, 1.0);

  /// Weighted learning score so every completed step, guide, or mastered quiz
  /// visibly advances overall progress.
  double get overallRatio =>
      ((stepRatio * 0.4) + (guideRatio * 0.3) + (quizRatio * 0.3))
          .clamp(0.0, 1.0);

  int get overallPercent => (overallRatio * 100).round();

  String get milestoneLabel {
    final percent = overallPercent;
    if (percent >= 80) return 'Formly Master';
    if (percent >= 50) return 'Form Pro';
    if (percent >= 20 || completedSteps > 0 || masteredQuizTopics > 0) {
      return 'Building Momentum';
    }
    return 'Getting Started';
  }
}

/// Visual learning progress overview card with an animated progress ring and
/// breakdown bars for guides, walkthrough steps, and quiz mastery.
class PersonalLearningProgressCard extends StatelessWidget {
  const PersonalLearningProgressCard({
    super.key,
    required this.snapshot,
  });

  final LearningProgressSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: snapshot.overallRatio),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return SizedBox(
                    width: 88,
                    height: 88,
                    child: CustomPaint(
                      painter: _ProgressRingPainter(
                        progress: value,
                        trackColor: colorScheme.surfaceContainerHighest,
                        activeColor: colorScheme.primary,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(value * 100).round()}%',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colorScheme.primary,
                              ),
                            ),
                            Text(
                              'overall',
                              style: textTheme.labelSmall?.copyWith(
                                color: palette.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      child: Text(
                        snapshot.milestoneLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Learning progress',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${snapshot.completedGuides} of ${snapshot.totalGuides} guides completed • ${snapshot.inProgressGuides} in progress',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _ProgressBreakdownRow(
            label: 'Guides completed',
            valueLabel: '${snapshot.completedGuides}/${snapshot.totalGuides}',
            ratio: snapshot.guideRatio,
            color: palette.success.foreground,
          ),
          const SizedBox(height: AppSpacing.sm),
          _ProgressBreakdownRow(
            label: 'Steps finished',
            valueLabel: '${snapshot.completedSteps}/${snapshot.totalSteps}',
            ratio: snapshot.stepRatio,
            color: colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.sm),
          _ProgressBreakdownRow(
            label: 'Quiz topics mastered',
            valueLabel:
                '${snapshot.masteredQuizTopics}/${snapshot.totalQuizTopics}',
            ratio: snapshot.quizRatio,
            color: colorScheme.secondary,
          ),
          if (snapshot.applicableDocuments > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _ProgressBreakdownRow(
              label: 'Documents marked ready',
              valueLabel:
                  '${snapshot.readyDocuments}/${snapshot.applicableDocuments}',
              ratio: snapshot.documentRatio,
              color: palette.info.foreground,
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressBreakdownRow extends StatelessWidget {
  const _ProgressBreakdownRow({
    required this.label,
    required this.valueLabel,
    required this.ratio,
    required this.color,
  });

  final String label;
  final String valueLabel;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              valueLabel,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: ratio.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 7,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (progress <= 0) return;
    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
