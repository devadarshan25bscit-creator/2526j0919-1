import 'package:flutter/material.dart';
import 'package:formly/features/forms/domain/form_item.dart';
import 'package:formly/features/forms/presentation/screens/form_editor_screen.dart';
import 'package:formly/features/forms/presentation/screens/forms_home_screen.dart';
import 'package:formly/features/settings/presentation/screens/settings_screen.dart';

/// Centralized named route configuration for Formly.
abstract final class AppRouter {
  static const String home = '/';
  static const String formEditor = '/forms/editor';
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case home:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const FormsHomeScreen(),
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
