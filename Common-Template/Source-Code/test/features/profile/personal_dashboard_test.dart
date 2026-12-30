import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/dashboard/presentation/controllers/guide_progress_controller.dart';
import 'package:formly/features/profile/presentation/screens/profile_screen.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';
import 'package:formly/features/quiz/presentation/controllers/quiz_controller.dart';

void main() {
  test('QuizController persists best scores and attempt history locally', () {
    final store = InMemoryLocalStore();
    final quiz = QuizController(localStore: store);

    quiz.startQuiz(QuizTopic.forms);
    for (var i = 0; i < quiz.questions.length; i++) {
      final correct = quiz.currentQuestion.correctIndex;
      // Miss Q1, get Q2–Q4 right (3/4 = 75%).
      quiz.selectOption(i == 0 ? (correct + 1) % 4 : correct);
      quiz.nextQuestion();
    }

    expect(quiz.completed, isTrue);
    expect(quiz.bestScoreFor(QuizTopic.forms), 3);
    expect(quiz.totalAttempts, 1);

    // Rehydrate a fresh controller from the same store.
    final restored = QuizController(localStore: store);
    expect(restored.bestScore, 3);
    expect(restored.bestScoreFor(QuizTopic.forms), 3);
    expect(restored.totalAttempts, 1);
    expect(restored.masteredTopicsCount, 1);
    expect(restored.averageAccuracyPercent, 75);
    expect(restored.latestAttempt?.topicLabel, 'Forms');
    expect(restored.latestAttempt?.score, 3);
    expect(restored.latestAttempt?.total, 4);
  });

  testWidgets(
    'Personal dashboard shows completed guides, quiz scores, saved forms, and learning progress',
    (tester) async {
      final store = InMemoryLocalStore();
      final guides = InMemoryGuidesRepository().fetchAll();
      final passport = guides.firstWhere((g) => g.id == 'guide-passport');
      final bank = guides.firstWhere((g) => g.id == 'guide-bank');

      // Seed 1 completed guide and 1 in-progress guide.
      final progress = GuideProgressController(localStore: store);
      for (var i = 0; i < passport.keySteps.length; i++) {
        progress.toggleStep(passport.id, i);
      }
      progress.toggleStep(bank.id, 0);

      // Seed 1 completed quiz attempt (Forms: 4/4 = 100%).
      final quiz = QuizController(localStore: store);
      quiz.startQuiz(QuizTopic.forms);
      for (var i = 0; i < quiz.questions.length; i++) {
        quiz.selectOption(quiz.currentQuestion.correctIndex);
        quiz.nextQuestion();
      }

      await tester.pumpWidget(
        FormlyApp(localStore: store, initialRoute: AppRouter.home),
      );
      await tester.pumpAndSettle();

      // Open Profile tab (Personal Dashboard).
      final navBar = find.byType(NavigationBar);
      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Profile')),
      );
      await tester.pumpAndSettle();

      final profileScroll = find
          .descendant(
            of: find.byType(ProfileScreen),
            matching: find.byType(Scrollable),
          )
          .first;

      expect(find.text('My Dashboard'), findsOneWidget);
      expect(find.text('Learning progress'), findsOneWidget);
      expect(find.text('1 of ${guides.length} guides completed • 1 in progress'), findsOneWidget);

      // Completed & in-progress guides section.
      await tester.scrollUntilVisible(
        find.text('Completed guides'),
        220,
        scrollable: profileScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Completed guides'), findsOneWidget);
      expect(find.text(passport.title), findsWidgets);
      expect(find.text(bank.title), findsWidgets);

      // Quiz scores section.
      await tester.scrollUntilVisible(
        find.text('Quiz scores'),
        220,
        scrollable: profileScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Quiz scores'), findsOneWidget);
      expect(find.text('Best 4/4'), findsOneWidget);
      expect(find.text('Recent attempts'), findsOneWidget);

      // Saved forms section.
      await tester.scrollUntilVisible(
        find.text('Saved forms'),
        220,
        scrollable: profileScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Saved forms'), findsOneWidget);
      expect(find.text('Bookmarked guides'), findsOneWidget);
    },
  );
}
