import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/theme/app_theme.dart';
import 'package:formly/features/auth/data/auth_repository.dart';
import 'package:formly/features/auth/presentation/controllers/auth_controller.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:formly/features/forms/data/forms_repository.dart';
import 'package:formly/features/forms/presentation/controllers/forms_controller.dart';
import 'package:formly/features/settings/presentation/controllers/theme_controller.dart';

/// Root widget wiring app-wide scope, theming, and navigation.
class FormlyApp extends StatefulWidget {
  const FormlyApp({
    super.key,
    this.authRepository,
    this.guidesRepository,
    this.formsRepository,
    this.initialRoute = AppRouter.splash,
  });

  final AuthRepository? authRepository;
  final GuidesRepository? guidesRepository;
  final FormsRepository? formsRepository;
  final String initialRoute;

  @override
  State<FormlyApp> createState() => _FormlyAppState();
}

class _FormlyAppState extends State<FormlyApp> {
  late final AuthController _authController;
  late final DashboardController _dashboardController;
  late final FormsController _formsController;
  late final ThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(
      repository: widget.authRepository ?? InMemoryAuthRepository(),
    );
    _dashboardController = DashboardController(
      repository: widget.guidesRepository ?? InMemoryGuidesRepository(),
    );
    _formsController = FormsController(
      repository: widget.formsRepository ?? InMemoryFormsRepository(),
    );
    _themeController = ThemeController();
  }

  @override
  void dispose() {
    _authController.dispose();
    _dashboardController.dispose();
    _formsController.dispose();
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      authController: _authController,
      dashboardController: _dashboardController,
      formsController: _formsController,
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
