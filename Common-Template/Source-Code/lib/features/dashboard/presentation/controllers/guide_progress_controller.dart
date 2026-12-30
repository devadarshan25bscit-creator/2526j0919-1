import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:formly/core/storage/formly_local_store.dart';

/// Tracks per-guide interactive application step progress persisted locally.
class GuideProgressController extends ChangeNotifier {
  GuideProgressController({FormlyLocalStore? localStore})
    : _localStore = localStore ?? InMemoryLocalStore() {
    _completedByGuide.addAll(_localStore.readCompletedSteps());
    _activeStepByGuide.addAll(_localStore.readActiveSteps());
  }

  final FormlyLocalStore _localStore;
  final Map<String, Set<int>> _completedByGuide = {};
  final Map<String, int> _activeStepByGuide = {};

  void _persist() {
    unawaited(_localStore.writeCompletedSteps(_completedByGuide));
    unawaited(_localStore.writeActiveSteps(_activeStepByGuide));
  }

  Set<String> get activeGuideIds => _completedByGuide.keys
      .where((id) => (_completedByGuide[id]?.isNotEmpty ?? false))
      .toSet();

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
    _persist();
    notifyListeners();
  }

  void toggleStep(String guideId, int stepIndex) {
    final set = _completedByGuide.putIfAbsent(guideId, () => <int>{});
    if (!set.add(stepIndex)) {
      set.remove(stepIndex);
    }
    _persist();
    notifyListeners();
  }

  void completeStepAndAdvance(
    String guideId,
    int stepIndex,
    int totalSteps,
  ) {
    final set = _completedByGuide.putIfAbsent(guideId, () => <int>{});
    set.add(stepIndex);

    for (var i = stepIndex + 1; i < totalSteps; i++) {
      if (!set.contains(i)) {
        _activeStepByGuide[guideId] = i;
        _persist();
        notifyListeners();
        return;
      }
    }
    for (var i = 0; i < stepIndex; i++) {
      if (!set.contains(i)) {
        _activeStepByGuide[guideId] = i;
        _persist();
        notifyListeners();
        return;
      }
    }
    _activeStepByGuide[guideId] = stepIndex;
    _persist();
    notifyListeners();
  }

  void resetGuide(String guideId) {
    _completedByGuide.remove(guideId);
    _activeStepByGuide[guideId] = 0;
    _persist();
    notifyListeners();
  }
}
