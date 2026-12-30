import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/achievements/domain/achievement_models.dart';
import 'package:formly/features/achievements/presentation/controllers/learning_rewards_controller.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/dashboard/presentation/controllers/guide_progress_controller.dart';
import 'package:formly/features/profile/presentation/screens/profile_screen.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';
import 'package:formly/features/quiz/presentation/controllers/quiz_controller.dart';

void main() {
  test(
    'LearningRewardsController tracks streaks, badges, milestones, and rewards locally',
    () {
      final store = InMemoryLocalStore();
      final rewards = LearningRewardsController(localStore: store);
      final day3 = DateTime(2026, 12, 30);

      rewards.recordActivity(now: DateTime(2026, 12, 28));
      rewards.recordActivity(now: DateTime(2026, 12, 29));
      rewards.recordActivity(now: day3);
      rewards.recordActivity(now: day3); // idempotent on same day

      expect(rewards.totalActiveDays, 3);
      expect(rewards.currentStreak(now: day3), 3);
      expect(rewards.longestStreak, 3);
      expect(rewards.recentSevenDays(now: day3).length, 7);

      const metrics = AchievementMetrics(
        completedSteps: 5,
        completedGuides: 1,
        readyDocuments: 3,
        savedGuides: 2,
        quizAttempts: 1,
        masteredTopics: 1,
        currentStreak: 3,
        longestStreak: 3,
      );

      final badges = rewards.evaluateBadges(metrics);
      expect(badges.every((b) => b.earned), isTrue);

      final beforeClaim = rewards.evaluateMilestone(metrics).totalPoints;
      rewards.claimReward('reward-first-guide');
      final afterClaim = rewards.evaluateMilestone(metrics).totalPoints;
      expect(afterClaim, beforeClaim + 35);

      // Restore from the same local store.
      final restored = LearningRewardsController(localStore: store);
      expect(restored.totalActiveDays, 3);
      expect(restored.longestStreak, 3);
      expect(restored.claimedRewardIds.contains('reward-first-guide'), isTrue);
    },
  );

  testWidgets(
    'Dashboard renders calm streaks, badges, milestones, and claimable rewards',
    (tester) async {
      final store = InMemoryLocalStore();
      final guides = InMemoryGuidesRepository().fetchAll();
      final passport = guides.firstWhere((g) => g.id == 'guide-passport');

      // Seed 1 completed guide + 3-day streak ending today.
      final progress = GuideProgressController(localStore: store);
      for (var i = 0; i < passport.keySteps.length; i++) {
        progress.toggleStep(passport.id, i);
      }

      final now = DateTime.now();
      final seededRewards = LearningRewardsController(localStore: store);
      seededRewards.recordActivity(now: now.subtract(const Duration(days: 2)));
      seededRewards.recordActivity(now: now.subtract(const Duration(days: 1)));
      seededRewards.recordActivity(now: now);

      // Seed 1 mastered quiz topic.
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

      // Switch to Profile tab (My Dashboard).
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

      await tester.scrollUntilVisible(
        find.text('Streaks & milestones'),
        220,
        scrollable: profileScroll,
      );
      await tester.pumpAndSettle();

      expect(find.text('Streaks & milestones'), findsOneWidget);
      expect(find.text('3-day learning streak'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Achievement badges'),
        220,
        scrollable: profileScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('First Step'), findsOneWidget);
      expect(find.text('Guide Finisher'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Claim +35'),
        220,
        scrollable: profileScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Claim +35'));
      await tester.pumpAndSettle();

      expect(find.text('Claimed'), findsOneWidget);
      expect(
        find.textContaining('Reward claimed: Guide Completion Bonus'),
        findsOneWidget,
      );
    },
  );
}
