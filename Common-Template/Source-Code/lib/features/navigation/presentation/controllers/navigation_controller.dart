import 'package:flutter/foundation.dart';

/// Named bottom-navigation destinations in Formly's main shell.
enum AppTab {
  home('Home'),
  explore('Explore'),
  saved('Saved'),
  quiz('Quiz'),
  profile('Profile');

  const AppTab(this.label);

  final String label;
}

/// Manages the active bottom navigation tab while keeping all tab states alive.
class NavigationController extends ChangeNotifier {
  NavigationController({AppTab initialTab = AppTab.home})
    : _currentTab = initialTab;

  AppTab _currentTab;

  AppTab get currentTab => _currentTab;
  int get currentIndex => _currentTab.index;

  void selectTab(AppTab tab) {
    if (_currentTab == tab) return;
    _currentTab = tab;
    notifyListeners();
  }

  void selectIndex(int index) {
    if (index < 0 || index >= AppTab.values.length) return;
    selectTab(AppTab.values[index]);
  }
}
