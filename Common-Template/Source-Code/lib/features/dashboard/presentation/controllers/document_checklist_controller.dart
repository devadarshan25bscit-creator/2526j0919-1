import 'package:flutter/foundation.dart';

/// User-selectable preparation status for each required document.
enum DocumentStatus {
  pending('Pending'),
  ready('Ready'),
  missing('Missing'),
  notApplicable('N/A');

  const DocumentStatus(this.label);

  final String label;
}

/// Manages per-guide tri-state document readiness (Ready / Missing / N/A)
/// across screens in Formly.
class DocumentChecklistController extends ChangeNotifier {
  final Map<String, Map<int, DocumentStatus>> _statusesByGuide = {};

  DocumentStatus statusFor(String guideId, int index) {
    return _statusesByGuide[guideId]?[index] ?? DocumentStatus.pending;
  }

  int countWithStatus(String guideId, DocumentStatus status) {
    final map = _statusesByGuide[guideId];
    if (map == null) return 0;
    return map.values.where((value) => value == status).length;
  }

  int readyCount(String guideId) =>
      countWithStatus(guideId, DocumentStatus.ready);

  int missingCount(String guideId) =>
      countWithStatus(guideId, DocumentStatus.missing);

  int notApplicableCount(String guideId) =>
      countWithStatus(guideId, DocumentStatus.notApplicable);

  int applicableTotal(String guideId, int totalDocuments) {
    final remaining = totalDocuments - notApplicableCount(guideId);
    return remaining < 0 ? 0 : remaining;
  }

  double progressFor(String guideId, int totalDocuments) {
    final applicable = applicableTotal(guideId, totalDocuments);
    if (applicable == 0) {
      return totalDocuments > 0 && notApplicableCount(guideId) == totalDocuments
          ? 1
          : 0;
    }
    return (readyCount(guideId) / applicable).clamp(0.0, 1.0);
  }

  bool hasAnySelection(String guideId) {
    final map = _statusesByGuide[guideId];
    if (map == null) return false;
    return map.values.any((status) => status != DocumentStatus.pending);
  }

  /// Sets [status] for the document at [index]. Tapping the already-active
  /// status toggles it back to [DocumentStatus.pending].
  void setStatus(String guideId, int index, DocumentStatus status) {
    final map = _statusesByGuide.putIfAbsent(
      guideId,
      () => <int, DocumentStatus>{},
    );
    if (map[index] == status) {
      map[index] = DocumentStatus.pending;
    } else {
      map[index] = status;
    }
    notifyListeners();
  }

  void resetGuide(String guideId) {
    if (!_statusesByGuide.containsKey(guideId)) return;
    _statusesByGuide.remove(guideId);
    notifyListeners();
  }
}
