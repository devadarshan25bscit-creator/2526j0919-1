import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:formly/features/explore/presentation/screens/explore_guides_screen.dart';
import 'package:formly/features/profile/presentation/screens/profile_screen.dart';
import 'package:formly/features/quiz/presentation/screens/quiz_screen.dart';
import 'package:formly/features/saved/presentation/screens/saved_guides_screen.dart';

/// Persistent 5-tab application shell preserving every tab's state with an
/// [IndexedStack] and smooth cross-fade transitions.
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  static const List<Widget> _tabs = [
    DashboardScreen(),
    ExploreGuidesScreen(),
    SavedGuidesScreen(),
    QuizScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final nav = scope.navigationController;
    final dashboard = scope.dashboardController;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([nav, dashboard]),
      builder: (context, _) {
        final currentIndex = nav.currentIndex;
        final savedCount = dashboard.savedCount;

        return Scaffold(
          body: IndexedStack(
            index: currentIndex,
            children: List.generate(_tabs.length, (index) {
              final isActive = index == currentIndex;
              return TickerMode(
                enabled: isActive,
                child: AnimatedOpacity(
                  opacity: isActive ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: _tabs[index],
                ),
              );
            }),
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border(top: BorderSide(color: palette.border)),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0x40000000)
                      : const Color(0x121E3A8A),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: nav.selectIndex,
              animationDuration: const Duration(milliseconds: 300),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Badge.count(
                    count: savedCount,
                    isLabelVisible: savedCount > 0,
                    backgroundColor: colorScheme.primary,
                    textColor: colorScheme.onPrimary,
                    child: const Icon(Icons.bookmark_outline_rounded),
                  ),
                  selectedIcon: Badge.count(
                    count: savedCount,
                    isLabelVisible: savedCount > 0,
                    backgroundColor: colorScheme.primary,
                    textColor: colorScheme.onPrimary,
                    child: const Icon(Icons.bookmark_rounded),
                  ),
                  label: 'Saved',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.quiz_outlined),
                  selectedIcon: Icon(Icons.quiz_rounded),
                  label: 'Quiz',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
