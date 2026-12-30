import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';
import 'package:formly/features/quiz/presentation/controllers/quiz_controller.dart';
import 'package:formly/features/quiz/presentation/screens/quiz_screen.dart';

void main() {
  group('QuizController', () {
    test('provides 4 questions for every topic and tracks best scores', () {
      final controller = QuizController();
      addTearDown(controller.dispose);

      for (final topic in QuizTopic.values) {
        expect(controller.questionCountFor(topic), 4);
      }

      controller.startQuiz(QuizTopic.eligibility);
      expect(controller.inSession, isTrue);
      expect(controller.questions.length, 4);

      for (var i = 0; i < 4; i++) {
        controller.selectOption(controller.currentQuestion.correctIndex);
        controller.nextQuestion();
      }

      expect(controller.completed, isTrue);
      expect(controller.score, 4);
      expect(controller.accuracyPercent, 100);
      expect(controller.bestScoreFor(QuizTopic.eligibility), 4);

      controller.exitToHub();
      expect(controller.inSession, isFalse);
    });
  });

  testWidgets('Quiz hub shows all 4 topics and plays a multiple-choice quiz', (
    tester,
  ) async {
    await tester.pumpWidget(const FormlyApp(initialRoute: AppRouter.home));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Quiz')),
    );
    await tester.pumpAndSettle();

    final quiz = find.byType(QuizScreen);
    for (final topic in ['Forms', 'Eligibility', 'Documents', 'Procedures']) {
      expect(
        find.descendant(of: quiz, matching: find.text(topic)),
        findsOneWidget,
      );
    }
    final quizScrollable = find
        .descendant(of: quiz, matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      find.text('Mixed Challenge'),
      200,
      scrollable: quizScrollable,
    );
    expect(find.text('Mixed Challenge'), findsOneWidget);

    // Start Documents quiz.
    final documentsTopic = find.descendant(
      of: quiz,
      matching: find.text('Documents'),
    );
    await tester.ensureVisible(documentsTopic);
    await tester.pumpAndSettle();
    await tester.tap(documentsTopic);
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 4'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('D'),
      150,
      scrollable: quizScrollable,
    );
    expect(find.text('D'), findsOneWidget);

    // Answer correctly and check instant feedback.
    final correctOption = find.text('Exactly as printed on your official ID');
    await tester.scrollUntilVisible(
      correctOption,
      -150,
      scrollable: quizScrollable,
    );
    await tester.ensureVisible(correctOption);
    await tester.pumpAndSettle();
    await tester.tap(correctOption);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Correct!'),
      200,
      scrollable: quizScrollable,
    );
    expect(find.text('Correct!'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Score: 1'),
      -200,
      scrollable: quizScrollable,
    );
    expect(find.text('Score: 1'), findsOneWidget);
  });

  testWidgets('Animated quiz results show summary, review, and retry missed', (
    tester,
  ) async {
    await tester.pumpWidget(const FormlyApp(initialRoute: AppRouter.home));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Quiz')),
    );
    await tester.pumpAndSettle();

    final quiz = find.byType(QuizScreen);
    final formsTopic = find.descendant(
      of: quiz,
      matching: find.text('Forms'),
    );
    await tester.ensureVisible(formsTopic);
    await tester.pumpAndSettle();
    await tester.tap(formsTopic);
    await tester.pumpAndSettle();

    final quizQuestions = formlyQuizQuestions
        .where((q) => q.topic == QuizTopic.forms)
        .toList();
    final quizScrollable = find
        .descendant(of: quiz, matching: find.byType(Scrollable))
        .first;

    for (var i = 0; i < quizQuestions.length; i++) {
      final q = quizQuestions[i];
      // Deliberately miss question 1, answer the rest correctly.
      final chosenIndex = i == 0 ? 0 : q.correctIndex;
      final optionFinder = find.text(q.options[chosenIndex]);
      await tester.scrollUntilVisible(
        optionFinder,
        150,
        scrollable: quizScrollable,
      );
      await tester.ensureVisible(optionFinder);
      await tester.pumpAndSettle();
      await tester.tap(optionFinder);
      await tester.pumpAndSettle();

      final nextLabel = i == quizQuestions.length - 1
          ? 'View Score'
          : 'Next Question';
      final nextBtn = find.text(nextLabel);
      await tester.scrollUntilVisible(
        nextBtn,
        200,
        scrollable: quizScrollable,
      );
      await tester.ensureVisible(nextBtn);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
    }

    expect(find.text('75%'), findsOneWidget);
    expect(find.text('3 / 4'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Performance summary'),
      200,
      scrollable: quizScrollable,
    );
    expect(find.text('Performance summary'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Topic breakdown'),
      200,
      scrollable: quizScrollable,
    );
    expect(find.text('Topic breakdown'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Retry Missed Questions (1)'),
      200,
      scrollable: quizScrollable,
    );
    expect(find.text('Retry Missed Questions (1)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Answer review'),
      200,
      scrollable: quizScrollable,
    );
    expect(find.text('Answer review'), findsOneWidget);
    expect(find.text('CORRECT ANSWER'), findsOneWidget);
  });
}
