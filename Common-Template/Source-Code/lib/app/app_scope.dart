import 'package:flutter/widgets.dart';
import 'package:formly/features/achievements/presentation/controllers/learning_rewards_controller.dart';
import 'package:formly/features/auth/presentation/controllers/auth_controller.dart';
import 'package:formly/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:formly/features/dashboard/presentation/controllers/document_checklist_controller.dart';
import 'package:formly/features/dashboard/presentation/controllers/guide_progress_controller.dart';
import 'package:formly/features/forms/presentation/controllers/forms_controller.dart';
import 'package:formly/features/navigation/presentation/controllers/navigation_controller.dart';
import 'package:formly/features/profile/presentation/controllers/profile_controller.dart';
import 'package:formly/features/quiz/presentation/controllers/quiz_controller.dart';
import 'package:formly/features/reminders/presentation/controllers/reminders_controller.dart';
import 'package:formly/features/search/presentation/controllers/formly_search_controller.dart';
import 'package:formly/features/settings/presentation/controllers/theme_controller.dart';

/// Holds app-level controllers and exposes them down the widget tree.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.navigationController,
    required this.authController,
    required this.profileController,
    required this.dashboardController,
    required this.guideProgressController,
    required this.documentChecklistController,
    required this.remindersController,
    required this.learningRewardsController,
    required this.formsController,
    required this.quizController,
    required this.searchController,
    required this.themeController,
    required super.child,
  });

  final NavigationController navigationController;
  final AuthController authController;
  final ProfileController profileController;
  final DashboardController dashboardController;
  final GuideProgressController guideProgressController;
  final DocumentChecklistController documentChecklistController;
  final RemindersController remindersController;
  final LearningRewardsController learningRewardsController;
  final FormsController formsController;
  final QuizController quizController;
  final FormlySearchController searchController;
  final ThemeController themeController;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(covariant AppScope oldWidget) {
    return navigationController != oldWidget.navigationController ||
        authController != oldWidget.authController ||
        profileController != oldWidget.profileController ||
        dashboardController != oldWidget.dashboardController ||
        guideProgressController != oldWidget.guideProgressController ||
        documentChecklistController != oldWidget.documentChecklistController ||
        remindersController != oldWidget.remindersController ||
        learningRewardsController != oldWidget.learningRewardsController ||
        formsController != oldWidget.formsController ||
        quizController != oldWidget.quizController ||
        searchController != oldWidget.searchController ||
        themeController != oldWidget.themeController;
  }
}
