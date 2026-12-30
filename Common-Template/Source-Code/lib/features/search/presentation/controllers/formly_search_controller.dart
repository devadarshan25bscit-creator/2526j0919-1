import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/forms/domain/form_item.dart';

/// Represents a guide result paired with an optional matched keyword label.
class GuideSearchMatch {
  const GuideSearchMatch({
    required this.guide,
    required this.score,
    this.matchedKeyword,
  });

  final FormGuide guide;
  final int score;
  final String? matchedKeyword;
}

/// Manages instant search across form names, categories, keywords,
/// live suggestions, and recent search history.
class FormlySearchController extends ChangeNotifier {
  FormlySearchController({
    List<String>? initialRecent,
    FormlyLocalStore? localStore,
  }) : _localStore = localStore ?? InMemoryLocalStore(),
       _recentSearches = List<String>.of(
         initialRecent ??
             localStore?.readRecentSearches() ??
             const ['Passport', 'KYC'],
       );

  final FormlyLocalStore _localStore;

  static const int _maxRecent = 6;

  static const List<String> popularSuggestions = [
    'Passport',
    'KYC',
    'Resume',
    'Scholarship',
    'Insurance claim',
    'Birth certificate',
    'Lease',
    'Loan',
  ];

  final List<String> _recentSearches;
  String _query = '';

  String get query => _query;
  List<String> get recentSearches => List.unmodifiable(_recentSearches);

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void clearQuery() {
    if (_query.isEmpty) return;
    _query = '';
    notifyListeners();
  }

  void recordSearch(String term) {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return;
    _recentSearches.removeWhere(
      (existing) => existing.toLowerCase() == trimmed.toLowerCase(),
    );
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > _maxRecent) {
      _recentSearches.removeRange(_maxRecent, _recentSearches.length);
    }
    unawaited(_localStore.writeRecentSearches(_recentSearches));
    notifyListeners();
  }

  void applySearchTerm(String term) {
    _query = term.trim();
    recordSearch(_query);
  }

  void removeRecent(String term) {
    _recentSearches.remove(term);
    unawaited(_localStore.writeRecentSearches(_recentSearches));
    notifyListeners();
  }

  void clearRecent() {
    if (_recentSearches.isEmpty) return;
    _recentSearches.clear();
    unawaited(_localStore.writeRecentSearches(_recentSearches));
    notifyListeners();
  }

  /// Dynamic search suggestions matching typed text across titles, categories,
  /// keywords, and popular topics.
  List<String> suggestionsFor(List<FormGuide> guides) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return popularSuggestions;

    final seen = <String>{};
    final results = <String>[];

    void tryAdd(String candidate) {
      final clean = candidate.trim();
      final lower = clean.toLowerCase();
      if (clean.isEmpty || lower == q || seen.contains(lower)) return;
      if (lower.contains(q)) {
        seen.add(lower);
        results.add(clean);
      }
    }

    for (final term in popularSuggestions) {
      tryAdd(term);
    }
    for (final category in GuideCategory.values) {
      tryAdd(category.label);
    }
    for (final guide in guides) {
      tryAdd(guide.title);
      for (final keyword in guide.keywords) {
        tryAdd(keyword);
      }
    }

    return results.take(6).toList(growable: false);
  }

  /// Instant ranked search across guide names, subtitles, categories,
  /// keywords, and document checklists.
  List<GuideSearchMatch> searchGuides(List<FormGuide> guides) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    final matches = <GuideSearchMatch>[];
    for (final guide in guides) {
      final title = guide.title.toLowerCase();
      final subtitle = guide.subtitle.toLowerCase();
      final category = guide.category.label.toLowerCase();

      int score = 0;
      String? matchedKeyword;

      if (title.startsWith(q)) {
        score = 100;
      } else if (title.contains(q)) {
        score = 80;
      } else if (category.contains(q)) {
        score = 65;
        matchedKeyword = guide.category.label;
      } else {
        for (final keyword in guide.keywords) {
          if (keyword.toLowerCase().contains(q)) {
            score = 55;
            matchedKeyword = keyword;
            break;
          }
        }
        if (score == 0 && subtitle.contains(q)) {
          score = 40;
        }
        if (score == 0 &&
            guide.checklist.any((item) => item.toLowerCase().contains(q))) {
          score = 30;
          matchedKeyword = 'Checklist';
        }
      }

      if (score > 0) {
        matches.add(
          GuideSearchMatch(
            guide: guide,
            score: score,
            matchedKeyword: matchedKeyword,
          ),
        );
      }
    }

    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }

  /// Instant matching across user-created workspace forms.
  List<FormItem> searchForms(List<FormItem> forms) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return forms
        .where(
          (form) =>
              form.title.toLowerCase().contains(q) ||
              form.description.toLowerCase().contains(q) ||
              form.status.label.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }
}
