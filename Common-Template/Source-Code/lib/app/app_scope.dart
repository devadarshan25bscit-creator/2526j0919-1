import 'package:flutter/widgets.dart';
import 'package:formly/features/auth/presentation/controllers/auth_controller.dart';
import 'package:formly/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:formly/features/forms/presentation/controllers/forms_controller.dart';
import 'package:formly/features/settings/presentation/controllers/theme_controller.dart';

/// Holds app-level controllers and exposes them down the widget tree.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.authController,
    required this.dashboardController,
    required this.formsController,
    required this.themeController,
    required super.child,
  });

  final AuthController authController;
  final DashboardController dashboardController;
  final FormsController formsController;
  final ThemeController themeController;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(covariant AppScope oldWidget) {
    return authController != oldWidget.authController ||
        dashboardController != oldWidget.dashboardController ||
        formsController != oldWidget.formsController ||
        themeController != oldWidget.themeController;
  }
}
