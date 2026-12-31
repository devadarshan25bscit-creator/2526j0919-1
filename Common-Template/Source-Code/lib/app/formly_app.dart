import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/core/theme/app_theme.dart';
import 'package:formly/features/achievements/presentation/controllers/learning_rewards_controller.dart';
import 'package:formly/features/auth/data/auth_repository.dart';
import 'package:formly/features/auth/presentation/controllers/auth_controller.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:formly/features/dashboard/presentation/controllers/document_checklist_controller.dart';
import 'package:formly/features/dashboard/presentation/controllers/guide_progress_controller.dart';
import 'package:formly/features/forms/data/forms_repository.dart';
import 'package:formly/features/forms/presentation/controllers/forms_controller.dart';
import 'package:formly/features/navigation/presentation/controllers/navigation_controller.dart';
import 'package:formly/features/profile/presentation/controllers/profile_controller.dart';
import 'package:formly/features/quiz/presentation/controllers/quiz_controller.dart';
import 'package:formly/features/reminders/presentation/controllers/reminders_controller.dart';
import 'package:formly/features/search/presentation/controllers/formly_search_controller.dart';
import 'package:formly/features/settings/presentation/controllers/theme_controller.dart';

/// Root widget wiring app-wide scope, local persistence, theming, and navigation.
class FormlyApp extends StatefulWidget {
  const FormlyApp({
    super.key,
    this.localStore,
    this.authRepository,
    this.guidesRepository,
    this.formsRepository,
    this.initialRoute = AppRouter.splash,
  });

  final FormlyLocalStore? localStore;
  final AuthRepository? authRepository;
  final GuidesRepository? guidesRepository;
  final FormsRepository? formsRepository;
  final String initialRoute;

  @override
  State<FormlyApp> createState() => _FormlyAppState();
}

class _FormlyAppState extends State<FormlyApp> {
  late final FormlyLocalStore _localStore;
  late final NavigationController _navigationController;
  late final AuthController _authController;
  late final ProfileController _profileController;
  late final DashboardController _dashboardController;
  late final GuideProgressController _guideProgressController;
  late final DocumentChecklistController _documentChecklistController;
  late final RemindersController _remindersController;
  late final LearningRewardsController _learningRewardsController;
  late final FormsController _formsController;
  late final QuizController _quizController;
  late final FormlySearchController _searchController;
  late final ThemeController _themeController;

  int _lastCompletedStepsTotal = 0;
  int _lastReadyDocsTotal = 0;
  int _lastQuizAttemptsTotal = 0;

  int _countCompletedSteps() {
    var total = 0;
    for (final guide in _dashboardController.allGuides) {
      total += _guideProgressController.completedCount(guide.id);
    }
    return total;
  }

  int _countReadyDocs() {
    var total = 0;
    for (final guide in _dashboardController.allGuides) {
      total += _documentChecklistController.readyCount(guide.id);
    }
    return total;
  }

  void _onGuideProgressChanged() {
    final next = _countCompletedSteps();
    if (next > _lastCompletedStepsTotal) {
      _learningRewardsController.recordActivity();
    }
    _lastCompletedStepsTotal = next;
  }

  void _onChecklistChanged() {
    final next = _countReadyDocs();
    if (next > _lastReadyDocsTotal) {
      _learningRewardsController.recordActivity();
    }
    _lastReadyDocsTotal = next;
  }

  void _onQuizChanged() {
    final next = _quizController.totalAttempts;
    if (next > _lastQuizAttemptsTotal) {
      _learningRewardsController.recordActivity();
    }
    _lastQuizAttemptsTotal = next;
  }

  @override
  void initState() {
    super.initState();
    _localStore = widget.localStore ?? InMemoryLocalStore();
    _navigationController = NavigationController();
    _authController = AuthController(
      repository: widget.authRepository ?? InMemoryAuthRepository(),
    );
    _profileController = ProfileController(localStore: _localStore);
    _dashboardController = DashboardController(
      repository: widget.guidesRepository ?? InMemoryGuidesRepository(),
      localStore: _localStore,
    );
    _guideProgressController = GuideProgressController(
      localStore: _localStore,
    );
    _documentChecklistController = DocumentChecklistController(
      localStore: _localStore,
    );
    _remindersController = RemindersController(localStore: _localStore);
    _learningRewardsController = LearningRewardsController(
      localStore: _localStore,
    );
    _formsController = FormsController(
      repository: widget.formsRepository ?? InMemoryFormsRepository(),
    );
    _quizController = QuizController(localStore: _localStore);
    _searchController = FormlySearchController(localStore: _localStore);
    _themeController = ThemeController(localStore: _localStore);

    _lastCompletedStepsTotal = _countCompletedSteps();
    _lastReadyDocsTotal = _countReadyDocs();
    _lastQuizAttemptsTotal = _quizController.totalAttempts;
    _guideProgressController.addListener(_onGuideProgressChanged);
    _documentChecklistController.addListener(_onChecklistChanged);
    _quizController.addListener(_onQuizChanged);
  }

  @override
  void dispose() {
    _guideProgressController.removeListener(_onGuideProgressChanged);
    _documentChecklistController.removeListener(_onChecklistChanged);
    _quizController.removeListener(_onQuizChanged);
    _navigationController.dispose();
    _authController.dispose();
    _profileController.dispose();
    _dashboardController.dispose();
    _guideProgressController.dispose();
    _documentChecklistController.dispose();
    _remindersController.dispose();
    _learningRewardsController.dispose();
    _formsController.dispose();
    _quizController.dispose();
    _searchController.dispose();
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      navigationController: _navigationController,
      authController: _authController,
      profileController: _profileController,
      dashboardController: _dashboardController,
      guideProgressController: _guideProgressController,
      documentChecklistController: _documentChecklistController,
      remindersController: _remindersController,
      learningRewardsController: _learningRewardsController,
      formsController: _formsController,
      quizController: _quizController,
      searchController: _searchController,
      themeController: _themeController,
      child: ListenableBuilder(
        listenable: _themeController,
        builder: (context, _) {
          final highContrast = _themeController.highContrast;
          final userScale = _themeController.textScale.factor;

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: highContrast ? AppTheme.lightHighContrast : AppTheme.light,
            darkTheme: highContrast ? AppTheme.darkHighContrast : AppTheme.dark,
            themeMode: _themeController.themeMode,
            initialRoute: widget.initialRoute,
            onGenerateRoute: AppRouter.onGenerateRoute,
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              final combinedFactor = (mediaQuery.textScaler.scale(1.0) *
                      userScale)
                  .clamp(0.9, 1.55);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: TextScaler.linear(combinedFactor),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
