import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/quiz/presentation/controllers/quiz_controller.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Interactive Form Knowledge Quiz helping users build confidence reading forms.
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = AppScope.of(context).quizController;

    return AppScaffold(
      title: 'Form Quiz',
      body: ListenableBuilder(
        listenable: quiz,
        builder: (context, _) {
          return quiz.completed
              ? _QuizSummaryView(quiz: quiz)
              : _QuizQuestionView(quiz: quiz);
        },
      ),
    );
  }
}

class _QuizQuestionView extends StatelessWidget {
  const _QuizQuestionView({required this.quiz});

  final QuizController quiz;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final question = quiz.currentQuestion;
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
              const AppIconBadge(
                icon: Icons.quiz_rounded,
                color: Colors.white,
                backgroundColor: Color(0x33FFFFFF),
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
                  child: Text(
                    question.explanation,
                    style: textTheme.bodyMedium?.copyWith(
                      color: quiz.selectedOption == question.correctIndex
                          ? palette.success.foreground
                          : palette.info.foreground,
                      fontWeight: FontWeight.w500,
                    ),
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
    required this.label,
    required this.selected,
    required this.isCorrect,
    required this.revealAnswer,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isCorrect;
  final bool revealAnswer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = FormlyPalette.of(context);

    Color borderColor = palette.border;
    Color bgColor = theme.colorScheme.surface;
    IconData leadingIcon = Icons.radio_button_unchecked_rounded;
    Color iconColor = palette.textTertiary;

    if (revealAnswer) {
      if (isCorrect) {
        borderColor = palette.success.foreground;
        bgColor = palette.success.background;
        leadingIcon = Icons.check_circle_rounded;
        iconColor = palette.success.foreground;
      } else if (selected) {
        borderColor = palette.danger.foreground;
        bgColor = palette.danger.background;
        leadingIcon = Icons.cancel_rounded;
        iconColor = palette.danger.foreground;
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
                Icon(leadingIcon, color: iconColor, size: 22),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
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
    final total = quiz.questions.length;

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
                'Quiz Complete!',
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'You scored ${quiz.score} out of $total',
                style: textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Best score: ${quiz.bestScore}/$total',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Try Again',
                icon: Icons.refresh_rounded,
                expand: true,
                onPressed: quiz.restart,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
