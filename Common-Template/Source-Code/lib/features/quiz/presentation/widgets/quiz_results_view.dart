import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_colors.dart';
import 'package:formly/core/theme/app_typography.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';
import 'package:formly/features/quiz/presentation/controllers/quiz_controller.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Animated quiz results experience showcasing score ring, celebration burst,
/// performance summary, per-topic breakdown, retry options, and full answer
/// review with plain-English explanations.
class QuizResultsView extends StatefulWidget {
  const QuizResultsView({
    super.key,
    required this.quiz,
  });

  final QuizController quiz;

  @override
  State<QuizResultsView> createState() => _QuizResultsViewState();
}

class _QuizResultsViewState extends State<QuizResultsView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _ringSweep;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;
  late final Animation<double> _burstProgress;

  bool _showMissedOnly = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _ringSweep = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.05, 0.78, curve: Curves.easeOutCubic),
    );
    _contentFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.75, curve: Curves.easeOut),
    );
    _contentSlide =
        Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.18, 0.75, curve: Curves.easeOutCubic),
          ),
        );
    _burstProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 1, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quiz = widget.quiz;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final palette = FormlyPalette.of(context);
    final textTheme = theme.textTheme;

    final total = quiz.questions.length;
    final targetRatio = total <= 0 ? 0.0 : quiz.score / total;
    final accuracy = quiz.accuracyPercent.round();
    final missedCount = quiz.incorrectCount;
    final breakdown = quiz.topicBreakdown;
    final reviewQuestions = _showMissedOnly
        ? quiz.missedQuestions
        : quiz.questions;

    final (headline, subtitle, ringTone) = switch (accuracy) {
      >= 85 => (
        'Outstanding mastery!',
        'You have a strong grasp of ${quiz.activeTopicLabel.toLowerCase()}.',
        palette.success,
      ),
      >= 60 => (
        'Great progress!',
        'Review any missed explanations below to lock in the details.',
        palette.info,
      ),
      _ => (
        'Good start — keep practicing!',
        'Use the explanations below and retry the questions you missed.',
        palette.warning,
      ),
    };

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      children: [
        // 1. Animated Score Hero Card with circular sweep & sparkle burst
        AppCard(
          variant: AppCardVariant.gradient,
          borderRadius: AppSpacing.radiusXl,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              StatusBadge(
                label: quiz.activeTopicLabel,
                color: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: 176,
                height: 152,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final sweepRatio = targetRatio * _ringSweep.value;
                    final displayPercent = (sweepRatio * 100).round();
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        if (accuracy >= 70)
                          CustomPaint(
                            size: const Size(176, 152),
                            painter: _CelebrationBurstPainter(
                              progress: _burstProgress.value,
                            ),
                          ),
                        CustomPaint(
                          size: const Size(134, 134),
                          painter: _ScoreRingPainter(
                            progress: sweepRatio,
                            trackColor: Colors.white.withValues(alpha: 0.2),
                            activeColor: accuracy >= 85
                                ? const Color(0xFF86EFAC)
                                : const Color(0xFFBAE6FD),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$displayPercent%',
                              style: textTheme.displaySmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontFeatures: AppTypography.tabularNumbers,
                              ),
                            ),
                            Text(
                              '${quiz.score} / $total',
                              style: textTheme.labelLarge?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontFeatures: AppTypography.tabularNumbers,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                headline,
                style: textTheme.headlineSmall?.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        FadeTransition(
          opacity: _contentFade,
          child: SlideTransition(
            position: _contentSlide,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 2. Performance Summary Metrics
                const AppSectionHeader(
                  title: 'Performance summary',
                  subtitle: 'Quick snapshot of this attempt',
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        label: 'Correct',
                        value: '${quiz.score}',
                        icon: Icons.check_circle_rounded,
                        tone: palette.success,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Expanded(
                      child: _MetricCard(
                        label: 'Missed',
                        value: '$missedCount',
                        icon: Icons.cancel_rounded,
                        tone: palette.danger,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Expanded(
                      child: _MetricCard(
                        label: 'Best',
                        value: '${quiz.bestScore}',
                        icon: Icons.emoji_events_rounded,
                        tone: ringTone,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // 3. Per-Topic Performance Breakdown
                if (breakdown.isNotEmpty) ...[
                  const AppSectionHeader(
                    title: 'Topic breakdown',
                    subtitle: 'See where you scored strongest',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    child: Column(
                      children: [
                        for (var i = 0; i < breakdown.length; i++) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.sm),
                          Builder(
                            builder: (context) {
                              final entry = breakdown[i];
                              final tone = entry.topic.toneFor(
                                palette,
                                isDark: isDark,
                              );
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        entry.topic.icon,
                                        size: 16,
                                        color: tone.foreground,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          entry.topic.label,
                                          style: textTheme.labelLarge,
                                        ),
                                      ),
                                      Text(
                                        '${entry.correct}/${entry.total}',
                                        style: textTheme.labelMedium?.copyWith(
                                          color: tone.foreground,
                                          fontFeatures:
                                              AppTypography.tabularNumbers,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  AnimatedBuilder(
                                    animation: _ringSweep,
                                    builder: (context, _) {
                                      return ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusPill,
                                        ),
                                        child: LinearProgressIndicator(
                                          value: entry.ratio * _ringSweep.value,
                                          minHeight: 7,
                                          backgroundColor: palette.surfaceMuted,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                tone.foreground,
                                              ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // 4. Retry & Navigation Options
                if (missedCount > 0) ...[
                  AppButton(
                    label: 'Retry Missed Questions ($missedCount)',
                    icon: Icons.replay_rounded,
                    expand: true,
                    onPressed: quiz.retryMissedOnly,
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  AppButton(
                    label: 'Retry Full Quiz',
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.secondary,
                    expand: true,
                    onPressed: quiz.restart,
                  ),
                ] else ...[
                  AppButton(
                    label: 'Retry Full Quiz',
                    icon: Icons.refresh_rounded,
                    expand: true,
                    onPressed: quiz.restart,
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: 'Choose Another Topic',
                  variant: AppButtonVariant.text,
                  expand: true,
                  onPressed: quiz.exitToHub,
                ),
                const SizedBox(height: AppSpacing.lg),

                // 5. Detailed Answer Review & Explanations
                AppSectionHeader(
                  title: 'Answer review',
                  subtitle: 'Correct answers & plain-English explanations',
                  trailing: missedCount > 0
                      ? ChoiceChip(
                          label: const Text('Missed only'),
                          selected: _showMissedOnly,
                          onSelected: (value) =>
                              setState(() => _showMissedOnly = value),
                        )
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < reviewQuestions.length; i++) ...[
                  _AnswerReviewCard(
                    question: reviewQuestions[i],
                    number: quiz.questions.indexOf(reviewQuestions[i]) + 1,
                    selectedIndex: quiz.answerFor(reviewQuestions[i].id),
                  ),
                  if (i < reviewQuestions.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Tip: Revisit Formly guides anytime to reinforce tricky fields.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tone,
  });

  final String label;
  final String value;
  final IconData icon;
  final SemanticTone tone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          Icon(icon, size: 20, color: tone.foreground),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              color: tone.foreground,
              fontFeatures: AppTypography.tabularNumbers,
            ),
          ),
          Text(label, style: textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _AnswerReviewCard extends StatelessWidget {
  const _AnswerReviewCard({
    required this.question,
    required this.number,
    required this.selectedIndex,
  });

  final QuizQuestion question;
  final int number;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final palette = FormlyPalette.of(context);
    final textTheme = theme.textTheme;
    final isCorrect = selectedIndex == question.correctIndex;
    final resultTone = isCorrect ? palette.success : palette.danger;
    final topicTone = question.topic.toneFor(palette, isDark: isDark);

    final userAnswer =
        (selectedIndex != null &&
            selectedIndex! >= 0 &&
            selectedIndex! < question.options.length)
        ? question.options[selectedIndex!]
        : 'No answer selected';
    final correctAnswer = question.options[question.correctIndex];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: 4,
            children: [
              StatusBadge(
                label: isCorrect ? 'Correct' : 'Incorrect',
                color: resultTone.foreground,
                backgroundColor: resultTone.background,
                icon: isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
              ),
              StatusBadge(
                label: question.topic.label,
                color: topicTone.foreground,
                backgroundColor: topicTone.background,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          Text(
            'Q$number. ${question.prompt}',
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          _ReviewAnswerBox(
            label: 'Your answer',
            text: userAnswer,
            tone: resultTone,
          ),
          if (!isCorrect) ...[
            const SizedBox(height: AppSpacing.xs),
            _ReviewAnswerBox(
              label: 'Correct answer',
              text: correctAnswer,
              tone: palette.success,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: palette.surfaceMuted,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    question.explanation,
                    style: textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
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

class _ReviewAnswerBox extends StatelessWidget {
  const _ReviewAnswerBox({
    required this.label,
    required this.text,
    required this.tone,
  });

  final String label;
  final String text;
  final SemanticTone tone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: textTheme.labelSmall?.copyWith(
              color: tone.foreground,
              fontSize: 10,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            text,
            style: textTheme.bodyMedium?.copyWith(
              color: tone.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  const _ScoreRingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, trackPaint);

    if (progress <= 0) return;
    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}

class _CelebrationBurstPainter extends CustomPainter {
  const _CelebrationBurstPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = Offset(size.width / 2, size.height / 2);
    final opacity = (1 - progress).clamp(0.0, 1.0);
    const colors = [
      Color(0xFFBAE6FD),
      Color(0xFF86EFAC),
      Color(0xFFFDE68A),
      AppColors.white,
    ];

    for (var i = 0; i < 12; i++) {
      final angle = (i * math.pi * 2) / 12;
      final distance = 58 + (progress * 26);
      final dotCenter = Offset(
        center.dx + math.cos(angle) * distance,
        center.dy + math.sin(angle) * distance,
      );
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: opacity * 0.9)
        ..isAntiAlias = true;
      canvas.drawCircle(dotCenter, 3.5 * (1 - progress * 0.4), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationBurstPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
