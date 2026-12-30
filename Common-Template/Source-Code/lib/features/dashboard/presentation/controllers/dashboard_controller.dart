import 'package:flutter/foundation.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';

/// Manages dashboard search, popular category filtering, recently viewed guides,
/// and saved (bookmarked) guides.
class DashboardController extends ChangeNotifier {
  DashboardController({required this._repository})
    : _guides = _repository.fetchAll(),
      _savedIds = {'guide-passport', 'guide-bank'};

  final GuidesRepository _repository;
  List<FormGuide> _guides;
  final Set<String> _savedIds;
  String _searchQuery = '';
  GuideCategory? _selectedCategory;

  List<FormGuide> get allGuides => _guides;
  String get searchQuery => _searchQuery;
  GuideCategory? get selectedCategory => _selectedCategory;

  Set<String> get savedIds => Set.unmodifiable(_savedIds);

  int get savedCount => _savedIds.length;

  bool isSaved(String guideId) => _savedIds.contains(guideId);

  List<FormGuide> get savedGuides =>
      _guides.where((g) => _savedIds.contains(g.id)).toList(growable: false);

  List<FormGuide> get featuredGuides {
    final matching = _filteredGuides.where((g) => g.isFeatured).toList();
    return List.unmodifiable(matching);
  }

  List<FormGuide> get recentlyViewedGuides {
    final viewed =
        _filteredGuides.where((g) => g.lastViewedAt != null).toList()
          ..sort((a, b) => b.lastViewedAt!.compareTo(a.lastViewedAt!));
    return List.unmodifiable(viewed);
  }

  List<FormGuide> get filteredGuides => List.unmodifiable(_filteredGuides);

  List<FormGuide> get _filteredGuides {
    final query = _searchQuery.trim().toLowerCase();
    return _guides.where((guide) {
      final matchesCategory =
          _selectedCategory == null || guide.category == _selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          guide.title.toLowerCase().contains(query) ||
          guide.subtitle.toLowerCase().contains(query) ||
          guide.category.label.toLowerCase().contains(query) ||
          guide.keywords.any((k) => k.toLowerCase().contains(query));
      return matchesCategory && matchesQuery;
    }).toList(growable: false);
  }

  bool get hasResults =>
      featuredGuides.isNotEmpty || recentlyViewedGuides.isNotEmpty;

  int countForCategory(GuideCategory category) {
    return _guides.where((g) => g.category == category).length;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void toggleCategory(GuideCategory category) {
    _selectedCategory = _selectedCategory == category ? null : category;
    notifyListeners();
  }

  void clearFilters() {
    if (_searchQuery.isEmpty && _selectedCategory == null) return;
    _searchQuery = '';
    _selectedCategory = null;
    notifyListeners();
  }

  void toggleSaved(String guideId) {
    if (!_savedIds.add(guideId)) {
      _savedIds.remove(guideId);
    }
    notifyListeners();
  }

  void markGuideViewed(String guideId) {
    _repository.markViewed(guideId, DateTime.now());
    _guides = _repository.fetchAll();
    notifyListeners();
  }
}
