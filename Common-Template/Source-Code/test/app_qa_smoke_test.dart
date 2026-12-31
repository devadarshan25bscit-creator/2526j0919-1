import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/achievements/presentation/controllers/learning_rewards_controller.dart';
import 'package:formly/features/profile/domain/profile_preferences.dart';
import 'package:formly/features/profile/presentation/controllers/profile_controller.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';
import 'package:formly/features/quiz/presentation/controllers/quiz_controller.dart';
import 'package:formly/features/reminders/presentation/controllers/reminders_controller.dart';
import 'package:formly/features/settings/presentation/controllers/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'SharedPreferencesLocalStore recovers cleanly from corrupt JSON across all keys',
    () async {
      SharedPreferences.setMockInitialValues({
        'formly.recently_viewed': '{not-json',
        'formly.document_statuses': '{bad',
        'formly.completed_steps': 'oops',
        'formly.active_steps': '[1,2]',
        'formly.reminders': '{broken',
        'formly.notification_prefs': 'nope',
        'formly.quiz_stats': 'corrupt',
        'formly.learning_activity': 'bad-data',
        'formly.profile_prefs': 'invalid',
        'formly.display_prefs': 'invalid',
      });

      final store = await SharedPreferencesLocalStore.create();
      final quiz = QuizController(localStore: store);
      final rewards = LearningRewardsController(localStore: store);
      final profile = ProfileController(localStore: store);
      final theme = ThemeController(localStore: store);
      final reminders = RemindersController(localStore: store);

      addTearDown(quiz.dispose);
      addTearDown(rewards.dispose);
      addTearDown(profile.dispose);
      addTearDown(theme.dispose);
      addTearDown(reminders.dispose);

      expect(store.readRecentlyViewedMillis(), isEmpty);
      expect(store.readDocumentStatuses(), isEmpty);
      expect(store.readCompletedSteps(), isEmpty);
      expect(store.readActiveSteps(), isEmpty);
      expect(quiz.totalAttempts, 0);
      expect(rewards.totalActiveDays, 0);
      expect(profile.language, AppLanguage.english);
      expect(theme.themeMode, ThemeMode.system);
      expect(reminders.reminders, isNotEmpty); // falls back to seed reminders
    },
  );

  test('QuizController guards double-taps and preserves best score on retry', () {
    final quiz = QuizController();
    addTearDown(quiz.dispose);

    quiz.startQuiz(QuizTopic.eligibility);
    for (var i = 0; i < quiz.questions.length; i++) {
      final correct = quiz.currentQuestion.correctIndex;
      if (i == 0) {
        // Miss Q1, then attempt to tap correct option after lock.
        quiz.selectOption((correct + 1) % 4);
        quiz.selectOption(correct);
      } else {
        quiz.selectOption(correct);
        quiz.selectOption(correct); // double tap must not double count
      }
      quiz.nextQuestion();
    }

    expect(quiz.score, 3);
    expect(quiz.bestScoreFor(QuizTopic.eligibility), 3);
    expect(quiz.missedQuestions.length, 1);

    quiz.retryMissedOnly();
    expect(quiz.isRetryMissedRound, isTrue);
    expect(quiz.questions.length, 1);
    quiz.selectOption(quiz.currentQuestion.correctIndex);
    quiz.nextQuestion();

    expect(quiz.completed, isTrue);
    // Best score for full topic round must remain 3 (not replaced by 1/1 retry).
    expect(quiz.bestScoreFor(QuizTopic.eligibility), 3);

    quiz.exitToHub();
    expect(quiz.inSession, isFalse);
  });

  testWidgets(
    'AppRouter safely handles missing guide arguments without crashing',
    (tester) async {
      await tester.pumpWidget(
        const FormlyApp(initialRoute: AppRouter.guideDetail),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);

      await tester.pumpWidget(
        const FormlyApp(initialRoute: AppRouter.guideWalkthrough),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
    },
  );

  testWidgets(
    'Core screens render cleanly in dark high-contrast mode with scaled text',
    (tester) async {
      final store = InMemoryLocalStore();
      final theme = ThemeController(localStore: store)
        ..setThemeMode(ThemeMode.dark)
        ..setHighContrast(true)
        ..setTextScale(AppTextScale.large);
      addTearDown(theme.dispose);

      for (final route in const [
        AppRouter.home,
        AppRouter.search,
        AppRouter.assistant,
        AppRouter.forms,
        AppRouter.formEditor,
        AppRouter.reminders,
        AppRouter.profileManagement,
        AppRouter.settings,
      ]) {
        await tester.pumpWidget(
          FormlyApp(
            key: ValueKey<String>(route),
            localStore: store,
            initialRoute: route,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Route $route threw');
      }
    },
  );
}
