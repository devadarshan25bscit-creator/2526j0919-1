import 'package:flutter/material.dart';
import 'package:formly/features/assistant/presentation/screens/assistant_screen.dart';
import 'package:formly/features/auth/presentation/screens/auth_screen.dart';
import 'package:formly/features/auth/presentation/screens/guest_access_screen.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/dashboard/presentation/screens/guide_detail_screen.dart';
import 'package:formly/features/dashboard/presentation/screens/guide_walkthrough_screen.dart';
import 'package:formly/features/navigation/presentation/screens/main_shell_screen.dart';
import 'package:formly/features/forms/domain/form_item.dart';
import 'package:formly/features/forms/presentation/screens/form_editor_screen.dart';
import 'package:formly/features/forms/presentation/screens/forms_home_screen.dart';
import 'package:formly/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:formly/features/profile/presentation/screens/profile_settings_screen.dart';
import 'package:formly/features/reminders/presentation/screens/reminders_screen.dart';
import 'package:formly/features/search/presentation/screens/formly_search_screen.dart';
import 'package:formly/features/settings/presentation/screens/settings_screen.dart';
import 'package:formly/features/splash/presentation/screens/splash_screen.dart';

/// Centralized named route configuration for Formly.
abstract final class AppRouter {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String auth = '/auth';
  static const String guestAccess = '/auth/guest';
  static const String home = '/';
  static const String assistant = '/assistant';
  static const String search = '/search';
  static const String forms = '/forms';
  static const String guideDetail = '/guides/detail';
  static const String guideWalkthrough = '/guides/walkthrough';
  static const String formEditor = '/forms/editor';
  static const String reminders = '/reminders';
  static const String profileManagement = '/profile/manage';
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return _fadeRoute(routeSettings, const SplashScreen());
      case onboarding:
        return _fadeRoute(routeSettings, const OnboardingScreen());
      case auth:
        final mode = routeSettings.arguments is AuthMode
            ? routeSettings.arguments! as AuthMode
            : AuthMode.login;
        return _fadeSlideRoute(routeSettings, AuthScreen(initialMode: mode));
      case guestAccess:
        return _fadeSlideRoute(routeSettings, const GuestAccessScreen());
      case home:
        return _fadeRoute(routeSettings, const MainShellScreen());
      case assistant:
        final guide = routeSettings.arguments is FormGuide
            ? routeSettings.arguments! as FormGuide
            : null;
        return _fadeSlideRoute(
          routeSettings,
          AssistantScreen(initialGuide: guide),
        );
      case search:
        final initialQuery = routeSettings.arguments is String
            ? routeSettings.arguments! as String
            : null;
        return _fadeSlideRoute(
          routeSettings,
          FormlySearchScreen(initialQuery: initialQuery),
        );
      case forms:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const FormsHomeScreen(),
        );
      case guideDetail:
        final guide = routeSettings.arguments;
        if (guide is! FormGuide) {
          return _fadeRoute(routeSettings, const MainShellScreen());
        }
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => GuideDetailScreen(guide: guide),
        );
      case guideWalkthrough:
        final guide = routeSettings.arguments;
        if (guide is! FormGuide) {
          return _fadeRoute(routeSettings, const MainShellScreen());
        }
        return _fadeSlideRoute(
          routeSettings,
          GuideWalkthroughScreen(guide: guide),
        );
      case formEditor:
        final item = routeSettings.arguments is FormItem
            ? routeSettings.arguments! as FormItem
            : null;
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => FormEditorScreen(existingItem: item),
        );
      case reminders:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const RemindersScreen(),
        );
      case profileManagement:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const ProfileSettingsScreen(),
        );
      case settings:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SettingsScreen(),
        );
      default:
        return _fadeRoute(routeSettings, const MainShellScreen());
    }
  }

  static PageRouteBuilder<void> _fadeRoute(
    RouteSettings settings,
    Widget child,
  ) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (_, _, _) => child,
      transitionsBuilder: (_, animation, _, page) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        child: page,
      ),
    );
  }

  static PageRouteBuilder<void> _fadeSlideRoute(
    RouteSettings settings,
    Widget child,
  ) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (_, _, _) => child,
      transitionsBuilder: (_, animation, _, page) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(curved),
            child: page,
          ),
        );
      },
    );
  }
}
