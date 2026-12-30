import 'package:flutter/material.dart';
import 'package:formly/features/forms/domain/form_item.dart';
import 'package:formly/features/forms/presentation/screens/form_editor_screen.dart';
import 'package:formly/features/forms/presentation/screens/forms_home_screen.dart';
import 'package:formly/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:formly/features/settings/presentation/screens/settings_screen.dart';
import 'package:formly/features/splash/presentation/screens/splash_screen.dart';

/// Centralized named route configuration for Formly.
abstract final class AppRouter {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String home = '/';
  static const String formEditor = '/forms/editor';
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return PageRouteBuilder<void>(
          settings: routeSettings,
          pageBuilder: (_, _, _) => const SplashScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        );
      case onboarding:
        return PageRouteBuilder<void>(
          settings: routeSettings,
          transitionDuration: const Duration(milliseconds: 360),
          pageBuilder: (_, _, _) => const OnboardingScreen(),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          ),
        );
      case home:
        return PageRouteBuilder<void>(
          settings: routeSettings,
          transitionDuration: const Duration(milliseconds: 360),
          pageBuilder: (_, _, _) => const FormsHomeScreen(),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          ),
        );
      case formEditor:
        final item = routeSettings.arguments is FormItem
            ? routeSettings.arguments! as FormItem
            : null;
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => FormEditorScreen(existingItem: item),
        );
      case settings:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SettingsScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const FormsHomeScreen(),
        );
    }
  }
}
