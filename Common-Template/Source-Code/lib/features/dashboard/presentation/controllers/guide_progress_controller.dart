import 'package:flutter/foundation.dart';

/// Tracks per-guide interactive application step progress across the app.
class GuideProgressController extends ChangeNotifier {
  final Map<String, Set<int>> _completedByGuide = {};
  final Map<String, int> _activeStepByGuide = {};

  Set<int> completedStepsFor(String guideId) {
    return Set.unmodifiable(_completedByGuide[guideId] ?? const <int>{});
  }

  int completedCount(String guideId) =>
      _completedByGuide[guideId]?.length ?? 0;

  bool isStepCompleted(String guideId, int stepIndex) {
    return _completedByGuide[guideId]?.contains(stepIndex) ?? false;
  }

  double progressFor(String guideId, int totalSteps) {
    if (totalSteps <= 0) return 0;
    return (completedCount(guideId) / totalSteps).clamp(0.0, 1.0);
  }

  bool isGuideCompleted(String guideId, int totalSteps) {
    if (totalSteps <= 0) return false;
    return completedCount(guideId) >= totalSteps;
  }

  int currentStepFor(String guideId, int totalSteps) {
    if (totalSteps <= 0) return 0;
    final stored = _activeStepByGuide[guideId];
    if (stored != null && stored >= 0 && stored < totalSteps) {
      return stored;
    }
    return nextPendingStep(guideId, totalSteps);
  }

  int nextPendingStep(String guideId, int totalSteps) {
    final completed = _completedByGuide[guideId] ?? const <int>{};
    for (var i = 0; i < totalSteps; i++) {
      if (!completed.contains(i)) return i;
    }
    return totalSteps > 0 ? totalSteps - 1 : 0;
  }

  void setCurrentStep(String guideId, int index, int totalSteps) {
    if (index < 0 || index >= totalSteps) return;
    if (_activeStepByGuide[guideId] == index) return;
    _activeStepByGuide[guideId] = index;
    notifyListeners();
  }

  void toggleStep(String guideId, int stepIndex) {
    final set = _completedByGuide.putIfAbsent(guideId, () => <int>{});
    if (!set.add(stepIndex)) {
      set.remove(stepIndex);
    }
    notifyListeners();
  }

  void completeStepAndAdvance(
    String guideId,
    int stepIndex,
    int totalSteps,
  ) {
    final set = _completedByGuide.putIfAbsent(guideId, () => <int>{});
    set.add(stepIndex);

    // Move to the next incomplete step if one remains.
    for (var i = stepIndex + 1; i < totalSteps; i++) {
      if (!set.contains(i)) {
        _activeStepByGuide[guideId] = i;
        notifyListeners();
        return;
      }
    }
    for (var i = 0; i < stepIndex; i++) {
      if (!set.contains(i)) {
        _activeStepByGuide[guideId] = i;
        notifyListeners();
        return;
      }
    }
    _activeStepByGuide[guideId] = stepIndex;
    notifyListeners();
  }

  void resetGuide(String guideId) {
    _completedByGuide.remove(guideId);
    _activeStepByGuide[guideId] = 0;
    notifyListeners();
  }
}
