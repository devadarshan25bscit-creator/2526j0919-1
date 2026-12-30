import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/core/theme/app_theme.dart';
import 'package:formly/features/auth/data/auth_repository.dart';
import 'package:formly/features/auth/presentation/controllers/auth_controller.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:formly/features/dashboard/presentation/controllers/document_checklist_controller.dart';
import 'package:formly/features/dashboard/presentation/controllers/guide_progress_controller.dart';
import 'package:formly/features/forms/data/forms_repository.dart';
import 'package:formly/features/forms/presentation/controllers/forms_controller.dart';
import 'package:formly/features/navigation/presentation/controllers/navigation_controller.dart';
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
  late final DashboardController _dashboardController;
  late final GuideProgressController _guideProgressController;
  late final DocumentChecklistController _documentChecklistController;
  late final RemindersController _remindersController;
  late final FormsController _formsController;
  late final QuizController _quizController;
  late final FormlySearchController _searchController;
  late final ThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _localStore = widget.localStore ?? InMemoryLocalStore();
    _navigationController = NavigationController();
    _authController = AuthController(
      repository: widget.authRepository ?? InMemoryAuthRepository(),
    );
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
    _formsController = FormsController(
      repository: widget.formsRepository ?? InMemoryFormsRepository(),
    );
    _quizController = QuizController(localStore: _localStore);
    _searchController = FormlySearchController(localStore: _localStore);
    _themeController = ThemeController();
  }

  @override
  void dispose() {
    _navigationController.dispose();
    _authController.dispose();
    _dashboardController.dispose();
    _guideProgressController.dispose();
    _documentChecklistController.dispose();
    _remindersController.dispose();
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
      dashboardController: _dashboardController,
      guideProgressController: _guideProgressController,
      documentChecklistController: _documentChecklistController,
      remindersController: _remindersController,
      formsController: _formsController,
      quizController: _quizController,
      searchController: _searchController,
      themeController: _themeController,
      child: ListenableBuilder(
        listenable: _themeController,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _themeController.themeMode,
            initialRoute: widget.initialRoute,
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}
