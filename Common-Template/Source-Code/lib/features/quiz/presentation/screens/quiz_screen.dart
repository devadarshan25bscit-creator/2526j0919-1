import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/forms/presentation/widgets/summary_stat_tile.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';
import 'package:formly/features/quiz/presentation/controllers/quiz_controller.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Interactive multi-topic Quiz Hub covering Forms, Eligibility, Documents,
/// and Application Procedures with A–D multiple-choice questions.
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = AppScope.of(context).quizController;

    return ListenableBuilder(
      listenable: quiz,
      builder: (context, _) {
        final title = !quiz.inSession
            ? 'Form Quizzes'
            : (quiz.completed ? 'Quiz Results' : quiz.activeTopicLabel);

        return AppScaffold(
          title: title,
          actions: [
            if (quiz.inSession)
              TextButton(
                onPressed: quiz.exitToHub,
                child: const Text('Topics'),
              ),
          ],
          body: !quiz.inSession
              ? _QuizHubView(quiz: quiz)
              : (quiz.completed
                    ? _QuizSummaryView(quiz: quiz)
                    : _QuizQuestionView(quiz: quiz)),
        );
      },
    );
  }
}

class _QuizHubView extends StatelessWidget {
  const _QuizHubView({required this.quiz});

  final QuizController quiz;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const topics = QuizTopic.values;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      children: [
        AppCard(
          variant: AppCardVariant.gradient,
          borderRadius: AppSpacing.radiusXl,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Practice Form Confidence',
                style: textTheme.headlineSmall?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                'Test your understanding of forms, eligibility, documents, and '
                'application steps with quick multiple-choice quizzes.',
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: SummaryStatTile(
                      label: 'Topics',
                      value: '${topics.length}',
                      icon: Icons.category_outlined,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  Expanded(
                    child: SummaryStatTile(
                      label: 'Questions',
                      value: '${quiz.allQuestions.length}',
                      icon: Icons.quiz_outlined,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  Expanded(
                    child: SummaryStatTile(
                      label: 'Best',
                      value: '${quiz.bestScore}',
                      icon: Icons.emoji_events_outlined,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const AppSectionHeader(
          title: 'Choose a quiz topic',
          subtitle: '4 focused multiple-choice rounds',
        ),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = AppSpacing.sm;
            final cardWidth = (constraints.maxWidth - spacing) / 2;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final topic in topics)
                  SizedBox(
                    width: cardWidth,
                    child: _TopicQuizCard(
                      topic: topic,
                      questionCount: quiz.questionCountFor(topic),
                      bestScore: quiz.bestScoreFor(topic),
                      tone: topic.toneFor(palette, isDark: isDark),
                      onTap: () => quiz.startQuiz(topic),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          variant: AppCardVariant.tonal,
          onTap: () => quiz.startQuiz(null),
          child: Row(
            children: [
              const AppIconBadge(
                icon: Icons.bolt_rounded,
                style: AppIconBadgeStyle.gradient,
                size: 46,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mixed Challenge', style: textTheme.titleSmall),
                    Text(
                      'All ${quiz.allQuestions.length} questions across every topic',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopicQuizCard extends StatelessWidget {
  const _TopicQuizCard({
    required this.topic,
    required this.questionCount,
    required this.bestScore,
    required this.tone,
    required this.onTap,
  });

  final QuizTopic topic;
  final int questionCount;
  final int bestScore;
  final SemanticTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon: topic.icon,
                color: tone.foreground,
                backgroundColor: tone.background,
                size: 40,
              ),
              const Spacer(),
              StatusBadge(
                label: '$questionCount Qs',
                color: tone.foreground,
                backgroundColor: tone.background,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            topic.label,
            style: textTheme.titleSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            topic.description,
            style: textTheme.bodySmall?.copyWith(color: palette.textTertiary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            bestScore > 0 ? 'Best: $bestScore/$questionCount' : 'Start quiz →',
            style: textTheme.labelSmall?.copyWith(
              color: tone.foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizQuestionView extends StatelessWidget {
  const _QuizQuestionView({required this.quiz});

  final QuizController quiz;

  static const List<String> _optionLetters = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final palette = FormlyPalette.of(context);
    final question = quiz.currentQuestion;
    final topicTone = question.topic.toneFor(palette, isDark: isDark);
    final progress = (quiz.currentIndex + 1) / quiz.questions.length;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      children: [
        Row(
          children: [
            StatusBadge(
              label:
                  'Question ${quiz.currentIndex + 1} of ${quiz.questions.length}',
              color: colorScheme.primary,
              backgroundColor: colorScheme.primaryContainer,
            ),
            const SizedBox(width: AppSpacing.xs),
            StatusBadge(
              label: question.topic.label,
              color: topicTone.foreground,
              backgroundColor: topicTone.background,
            ),
            const Spacer(),
            Text(
              'Score: ${quiz.score}',
              style: textTheme.labelLarge?.copyWith(color: colorScheme.primary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: palette.surfaceMuted,
            valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          variant: AppCardVariant.gradient,
          borderRadius: AppSpacing.radiusXl,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIconBadge(
                icon: question.topic.icon,
                color: Colors.white,
                backgroundColor: const Color(0x33FFFFFF),
                size: 40,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                question.prompt,
                style: textTheme.titleLarge?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < question.options.length; i++) ...[
          _OptionTile(
            letter: i < _optionLetters.length ? _optionLetters[i] : '${i + 1}',
            label: question.options[i],
            selected: quiz.selectedOption == i,
            isCorrect: i == question.correctIndex,
            revealAnswer: quiz.hasAnswered,
            onTap: () => quiz.selectOption(i),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (quiz.hasAnswered) ...[
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: quiz.selectedOption == question.correctIndex
                  ? palette.success.background
                  : palette.info.background,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  quiz.selectedOption == question.correctIndex
                      ? Icons.check_circle_rounded
                      : Icons.lightbulb_outline_rounded,
                  size: 20,
                  color: quiz.selectedOption == question.correctIndex
                      ? palette.success.foreground
                      : palette.info.foreground,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quiz.selectedOption == question.correctIndex
                            ? 'Correct!'
                            : 'Good to know',
                        style: textTheme.labelLarge?.copyWith(
                          color: quiz.selectedOption == question.correctIndex
                              ? palette.success.foreground
                              : palette.info.foreground,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        question.explanation,
                        style: textTheme.bodyMedium?.copyWith(
                          color: quiz.selectedOption == question.correctIndex
                              ? palette.success.foreground
                              : palette.info.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: quiz.isLastQuestion ? 'View Score' : 'Next Question',
            icon: Icons.arrow_forward_rounded,
            expand: true,
            onPressed: quiz.nextQuestion,
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.label,
    required this.selected,
    required this.isCorrect,
    required this.revealAnswer,
    required this.onTap,
  });

  final String letter;
  final String label;
  final bool selected;
  final bool isCorrect;
  final bool revealAnswer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final palette = FormlyPalette.of(context);

    Color borderColor = palette.border;
    Color bgColor = colorScheme.surface;
    Color badgeBg = palette.surfaceMuted;
    Color badgeFg = colorScheme.primary;
    Widget? trailing;

    if (revealAnswer) {
      if (isCorrect) {
        borderColor = palette.success.foreground;
        bgColor = palette.success.background;
        badgeBg = palette.success.foreground;
        badgeFg = Colors.white;
        trailing = Icon(
          Icons.check_circle_rounded,
          color: palette.success.foreground,
          size: 22,
        );
      } else if (selected) {
        borderColor = palette.danger.foreground;
        bgColor = palette.danger.background;
        badgeBg = palette.danger.foreground;
        badgeFg = Colors.white;
        trailing = Icon(
          Icons.cancel_rounded,
          color: palette.danger.foreground,
          size: 22,
        );
      }
    }

    final radius = BorderRadius.circular(AppSpacing.radiusMd);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        border: Border.all(
          color: borderColor,
          width: (revealAnswer && (isCorrect || selected)) ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: revealAnswer ? null : onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Text(
                    letter,
                    style: theme.textTheme.labelLarge?.copyWith(color: badgeFg),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(label, style: theme.textTheme.bodyLarge),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizSummaryView extends StatelessWidget {
  const _QuizSummaryView({required this.quiz});

  final QuizController quiz;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);
    final total = quiz.questions.length;
    final accuracy = quiz.accuracyPercent.round();
    final headline = accuracy >= 80
        ? 'Excellent work!'
        : (accuracy >= 50 ? 'Solid progress!' : 'Good start — keep practicing!');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIconBadge(
                icon: Icons.emoji_events_rounded,
                style: AppIconBadgeStyle.gradient,
                size: 68,
                iconSize: 32,
                borderRadius: AppSpacing.radiusLg,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                headline,
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'You scored ${quiz.score} out of $total in ${quiz.activeTopicLabel}',
                style: textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              StatusBadge(
                label: '$accuracy% accuracy',
                color: accuracy >= 50
                    ? palette.success.foreground
                    : palette.warning.foreground,
                backgroundColor: accuracy >= 50
                    ? palette.success.background
                    : palette.warning.background,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Retry Quiz',
                icon: Icons.refresh_rounded,
                expand: true,
                onPressed: quiz.restart,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: 'Choose Another Topic',
                variant: AppButtonVariant.secondary,
                expand: true,
                onPressed: quiz.exitToHub,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
