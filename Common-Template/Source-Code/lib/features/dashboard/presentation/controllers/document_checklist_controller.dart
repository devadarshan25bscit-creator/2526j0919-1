import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:formly/core/storage/formly_local_store.dart';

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
/// persisted locally across app sessions.
class DocumentChecklistController extends ChangeNotifier {
  DocumentChecklistController({FormlyLocalStore? localStore})
    : _localStore = localStore ?? InMemoryLocalStore() {
    _hydrate();
  }

  final FormlyLocalStore _localStore;
  final Map<String, Map<int, DocumentStatus>> _statusesByGuide = {};

  void _hydrate() {
    final raw = _localStore.readDocumentStatuses();
    for (final entry in raw.entries) {
      final parsed = <int, DocumentStatus>{};
      for (final item in entry.value.entries) {
        final match = DocumentStatus.values.where(
          (value) => value.name == item.value,
        );
        if (match.isNotEmpty) {
          parsed[item.key] = match.first;
        }
      }
      if (parsed.isNotEmpty) {
        _statusesByGuide[entry.key] = parsed;
      }
    }
  }

  void _persist() {
    final encoded = <String, Map<int, String>>{
      for (final entry in _statusesByGuide.entries)
        entry.key: {
          for (final item in entry.value.entries)
            if (item.value != DocumentStatus.pending)
              item.key: item.value.name,
        },
    };
    unawaited(_localStore.writeDocumentStatuses(encoded));
  }

  Set<String> get activeGuideIds => _statusesByGuide.keys
      .where(hasAnySelection)
      .toSet();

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
    _persist();
    notifyListeners();
  }

  void resetGuide(String guideId) {
    if (!_statusesByGuide.containsKey(guideId)) return;
    _statusesByGuide.remove(guideId);
    _persist();
    notifyListeners();
  }
}
