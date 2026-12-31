import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';

/// Manages dashboard search, popular category filtering, recently viewed guides,
/// and saved (bookmarked) guides with local persistence.
class DashboardController extends ChangeNotifier {
  DashboardController({
    required this._repository,
    FormlyLocalStore? localStore,
  }) : _localStore = localStore ?? InMemoryLocalStore(),
       _guides = _repository.fetchAll(),
       _savedIds = {
         ...(localStore?.readSavedGuideIds() ??
             const ['guide-passport', 'guide-bank']),
       } {
    _hydrateRecentlyViewed();
  }

  final GuidesRepository _repository;
  final FormlyLocalStore _localStore;
  List<FormGuide> _guides;
  final Set<String> _savedIds;
  String _searchQuery = '';
  GuideCategory? _selectedCategory;
  List<FormGuide>? _filteredCache;
  List<FormGuide>? _featuredCache;
  List<FormGuide>? _recentCache;

  void _invalidateCaches() {
    _filteredCache = null;
    _featuredCache = null;
    _recentCache = null;
  }

  void _hydrateRecentlyViewed() {
    final stored = _localStore.readRecentlyViewedMillis();
    if (stored.isEmpty) return;
    for (final entry in stored.entries) {
      _repository.markViewed(
        entry.key,
        DateTime.fromMillisecondsSinceEpoch(entry.value),
      );
    }
    _guides = _repository.fetchAll();
    _invalidateCaches();
  }

  List<FormGuide> get allGuides => _guides;
  String get searchQuery => _searchQuery;
  GuideCategory? get selectedCategory => _selectedCategory;

  Set<String> get savedIds => Set.unmodifiable(_savedIds);
  int get savedCount => _savedIds.length;
  bool isSaved(String guideId) => _savedIds.contains(guideId);

  List<FormGuide> get savedGuides =>
      _guides.where((g) => _savedIds.contains(g.id)).toList(growable: false);

  List<FormGuide> get allRecentlyViewedGuides {
    final viewed = _guides.where((g) => g.lastViewedAt != null).toList()
      ..sort((a, b) => b.lastViewedAt!.compareTo(a.lastViewedAt!));
    return List.unmodifiable(viewed);
  }

  List<FormGuide> get featuredGuides {
    return _featuredCache ??= List.unmodifiable(
      _filteredGuides.where((g) => g.isFeatured),
    );
  }

  List<FormGuide> get recentlyViewedGuides {
    if (_recentCache != null) return _recentCache!;
    final viewed =
        _filteredGuides.where((g) => g.lastViewedAt != null).toList()
          ..sort((a, b) => b.lastViewedAt!.compareTo(a.lastViewedAt!));
    return _recentCache = List.unmodifiable(viewed);
  }

  List<FormGuide> get filteredGuides => _filteredGuides;

  List<FormGuide> get _filteredGuides {
    if (_filteredCache != null) return _filteredCache!;
    final query = _searchQuery.trim().toLowerCase();
    return _filteredCache = List.unmodifiable(
      _guides.where((guide) {
        final matchesCategory =
            _selectedCategory == null || guide.category == _selectedCategory;
        final matchesQuery =
            query.isEmpty ||
            guide.title.toLowerCase().contains(query) ||
            guide.subtitle.toLowerCase().contains(query) ||
            guide.category.label.toLowerCase().contains(query) ||
            guide.keywords.any((k) => k.toLowerCase().contains(query));
        return matchesCategory && matchesQuery;
      }),
    );
  }

  bool get hasResults =>
      featuredGuides.isNotEmpty || recentlyViewedGuides.isNotEmpty;

  int countForCategory(GuideCategory category) {
    return _guides.where((g) => g.category == category).length;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _invalidateCaches();
    notifyListeners();
  }

  void toggleCategory(GuideCategory category) {
    _selectedCategory = _selectedCategory == category ? null : category;
    _invalidateCaches();
    notifyListeners();
  }

  void clearFilters() {
    if (_searchQuery.isEmpty && _selectedCategory == null) return;
    _searchQuery = '';
    _selectedCategory = null;
    _invalidateCaches();
    notifyListeners();
  }

  void toggleSaved(String guideId) {
    if (!_savedIds.add(guideId)) {
      _savedIds.remove(guideId);
    }
    unawaited(_localStore.writeSavedGuideIds(_savedIds.toList()));
    notifyListeners();
  }

  void markGuideViewed(String guideId) {
    final now = DateTime.now();
    _repository.markViewed(guideId, now);
    _guides = _repository.fetchAll();
    _invalidateCaches();
    final map = <String, int>{
      for (final guide in _guides)
        if (guide.lastViewedAt != null)
          guide.id: guide.lastViewedAt!.millisecondsSinceEpoch,
    };
    unawaited(_localStore.writeRecentlyViewedMillis(map));
    notifyListeners();
  }
}
