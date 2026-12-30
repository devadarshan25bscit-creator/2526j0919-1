import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/achievements/domain/achievement_models.dart';
import 'package:formly/features/achievements/presentation/widgets/learning_streaks_badges_section.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/forms/presentation/widgets/summary_stat_tile.dart';
import 'package:formly/features/navigation/presentation/controllers/navigation_controller.dart';
import 'package:formly/features/profile/presentation/widgets/personal_guides_section.dart';
import 'package:formly/features/profile/presentation/widgets/personal_learning_progress_card.dart';
import 'package:formly/features/profile/presentation/widgets/personal_quiz_scores_card.dart';
import 'package:formly/features/profile/presentation/widgets/personal_saved_forms_section.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';

/// Personal dashboard & profile tab displaying completed guides, quiz scores,
/// saved forms, overall learning progress, theme preferences, and shortcuts.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final auth = scope.authController;
    final profile = scope.profileController;
    final dashboard = scope.dashboardController;
    final guideProgress = scope.guideProgressController;
    final checklist = scope.documentChecklistController;
    final forms = scope.formsController;
    final quiz = scope.quizController;
    final reminders = scope.remindersController;
    final rewardsController = scope.learningRewardsController;
    final themeController = scope.themeController;
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);

    return AppScaffold(
      title: 'My Dashboard',
      actions: [
        IconButton(
          tooltip: 'Reminders',
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRouter.reminders),
        ),
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRouter.settings),
        ),
      ],
      body: ListenableBuilder(
        listenable: Listenable.merge([
          auth,
          profile,
          dashboard,
          guideProgress,
          checklist,
          forms,
          quiz,
          reminders,
          rewardsController,
          themeController,
        ]),
        builder: (context, _) {
          final user = auth.currentUser;
          final displayName = profile.resolveDisplayName(user);
          final resolvedEmail = profile.resolveEmail(user);
          final allGuides = dashboard.allGuides;

          final completedGuides = <FormGuide>[];
          final inProgressGuides = <FormGuide>[];
          var totalSteps = 0;
          var completedSteps = 0;
          var readyDocs = 0;
          var applicableDocs = 0;

          for (final guide in allGuides) {
            final stepCount = guide.keySteps.length;
            final doneCount = guideProgress.completedCount(guide.id);
            totalSteps += stepCount;
            completedSteps += doneCount.clamp(0, stepCount);

            if (guideProgress.isGuideCompleted(guide.id, stepCount)) {
              completedGuides.add(guide);
            } else if (doneCount > 0) {
              inProgressGuides.add(guide);
            }

            if (checklist.hasAnySelection(guide.id)) {
              readyDocs += checklist.readyCount(guide.id);
              applicableDocs += checklist.applicableTotal(
                guide.id,
                guide.checklist.length,
              );
            }
          }

          final snapshot = LearningProgressSnapshot(
            completedGuides: completedGuides.length,
            totalGuides: allGuides.length,
            inProgressGuides: inProgressGuides.length,
            completedSteps: completedSteps,
            totalSteps: totalSteps,
            readyDocuments: readyDocs,
            applicableDocuments: applicableDocs,
            masteredQuizTopics: quiz.masteredTopicsCount,
            totalQuizTopics: QuizTopic.values.length,
          );

          final streak = rewardsController.currentStreak();
          final longestStreak = rewardsController.longestStreak;
          final metrics = AchievementMetrics(
            completedSteps: completedSteps,
            completedGuides: completedGuides.length,
            readyDocuments: readyDocs,
            savedGuides: dashboard.savedCount,
            quizAttempts: quiz.totalAttempts,
            masteredTopics: quiz.masteredTopicsCount,
            currentStreak: streak,
            longestStreak: longestStreak,
          );
          final milestone = rewardsController.evaluateMilestone(metrics);
          final badges = rewardsController.evaluateBadges(metrics);
          final rewards = rewardsController.evaluateRewards(metrics);

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              // User Hero Card
              AppCard(
                variant: AppCardVariant.gradient,
                borderRadius: AppSpacing.radiusXl,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            displayName.trim().isEmpty
                                ? 'G'
                                : displayName.trim()[0].toUpperCase(),
                            style: textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                resolvedEmail.isNotEmpty
                                    ? resolvedEmail
                                    : (user == null
                                          ? 'Sign in to personalize Formly'
                                          : 'Guest session (local only)'),
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Manage profile',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.16,
                            ),
                          ),
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(AppRouter.profileManagement),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: SummaryStatTile(
                            label: 'Completed',
                            value: '${completedGuides.length}',
                            icon: Icons.task_alt_rounded,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Expanded(
                          child: SummaryStatTile(
                            label: 'Forms',
                            value: '${forms.allItems.length}',
                            icon: Icons.description_outlined,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Expanded(
                          child: SummaryStatTile(
                            label: 'Saved',
                            value: '${dashboard.savedCount}',
                            icon: Icons.bookmark_outline_rounded,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Learning Progress Overview
              PersonalLearningProgressCard(snapshot: snapshot),
              const SizedBox(height: AppSpacing.lg),

              // Calm Learning Streaks, Milestones, Badges & Rewards
              LearningStreaksBadgesSection(
                currentStreak: streak,
                longestStreak: longestStreak,
                recentDays: rewardsController.recentSevenDays(),
                milestone: milestone,
                badges: badges,
                rewards: rewards,
                onClaimReward: (reward) {
                  rewardsController.claimReward(reward.id);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(
                          'Reward claimed: ${reward.title} (+${reward.points} pts)',
                        ),
                      ),
                    );
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // Completed & In-Progress Guides
              PersonalGuidesSection(
                completedGuides: completedGuides,
                inProgressGuides: inProgressGuides,
                progressController: guideProgress,
                onOpenGuide: (guide) {
                  dashboard.markGuideViewed(guide.id);
                  Navigator.of(context).pushNamed(
                    AppRouter.guideDetail,
                    arguments: guide,
                  );
                },
                onResumeWalkthrough: (guide) {
                  dashboard.markGuideViewed(guide.id);
                  Navigator.of(context).pushNamed(
                    AppRouter.guideWalkthrough,
                    arguments: guide,
                  );
                },
                onExploreGuides: () =>
                    scope.navigationController.selectTab(AppTab.explore),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Quiz Scores & History
              PersonalQuizScoresSection(
                quiz: quiz,
                onStartTopic: (topic) {
                  quiz.startQuiz(topic);
                  scope.navigationController.selectTab(AppTab.quiz);
                },
                onOpenQuizHub: () {
                  quiz.exitToHub();
                  scope.navigationController.selectTab(AppTab.quiz);
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // Saved Forms & Bookmarked Guides
              PersonalSavedFormsSection(
                savedForms: forms.allItems,
                savedGuides: dashboard.savedGuides,
                onOpenForm: (item) => Navigator.of(context).pushNamed(
                  AppRouter.formEditor,
                  arguments: item,
                ),
                onManageForms: () =>
                    Navigator.of(context).pushNamed(AppRouter.forms),
                onCreateForm: () =>
                    Navigator.of(context).pushNamed(AppRouter.formEditor),
                onOpenGuide: (guide) {
                  dashboard.markGuideViewed(guide.id);
                  Navigator.of(context).pushNamed(
                    AppRouter.guideDetail,
                    arguments: guide,
                  );
                },
                onOpenSavedGuides: () =>
                    scope.navigationController.selectTab(AppTab.saved),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Preferences
              const AppSectionHeader(title: 'Preferences'),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AppIconBadge(
                          icon: Icons.palette_outlined,
                          size: 38,
                          iconSize: 18,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Theme mode', style: textTheme.titleSmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('System'),
                            icon: Icon(Icons.brightness_auto_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Light'),
                            icon: Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                            icon: Icon(Icons.dark_mode_outlined),
                          ),
                        ],
                        selected: {themeController.themeMode},
                        onSelectionChanged: (selection) =>
                            themeController.setThemeMode(selection.first),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Shortcuts
              const AppSectionHeader(title: 'Shortcuts'),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ProfileActionRow(
                      icon: Icons.manage_accounts_outlined,
                      title: 'Profile Management',
                      subtitle:
                          'Edit details • ${profile.language.label} • alerts',
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRouter.profileManagement),
                    ),
                    Divider(color: palette.border, height: 1),
                    _ProfileActionRow(
                      icon: Icons.auto_awesome_outlined,
                      title: 'Formly Assistant',
                      subtitle: 'Ask questions using verified guides',
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRouter.assistant),
                    ),
                    Divider(color: palette.border, height: 1),
                    _ProfileActionRow(
                      icon: Icons.folder_outlined,
                      title: 'My Forms',
                      subtitle: 'Manage and edit your saved forms',
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRouter.forms),
                    ),
                    Divider(color: palette.border, height: 1),
                    _ProfileActionRow(
                      icon: Icons.notifications_outlined,
                      title: 'Reminders & Notifications',
                      subtitle:
                          '${reminders.upcomingCount} upcoming • optional alerts',
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRouter.reminders),
                    ),
                    Divider(color: palette.border, height: 1),
                    _ProfileActionRow(
                      icon: Icons.settings_outlined,
                      title: 'Settings & Design System',
                      subtitle: 'Palette, branding, and app info',
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRouter.settings),
                    ),
                    Divider(color: palette.border, height: 1),
                    _ProfileActionRow(
                      icon: Icons.explore_outlined,
                      title: 'Replay Intro Tour',
                      subtitle: 'Revisit Formly onboarding slides',
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRouter.onboarding),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: user == null
                    ? 'Sign In or Register'
                    : (user.isGuest ? 'Switch to Account' : 'Sign Out'),
                icon: user == null ? Icons.login_rounded : Icons.logout_rounded,
                variant: AppButtonVariant.secondary,
                expand: true,
                onPressed: () {
                  auth.signOut();
                  scope.navigationController.selectTab(AppTab.home);
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRouter.auth,
                    (_) => false,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileActionRow extends StatelessWidget {
  const _ProfileActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            AppIconBadge(
              icon: icon,
              size: 38,
              iconSize: 18,
              borderRadius: AppSpacing.radiusSm,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: palette.textTertiary),
          ],
        ),
      ),
    );
  }
}
