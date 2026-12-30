import 'package:flutter/material.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';

/// Curated feed views available inside Formly's Explore screen.
enum ExploreFeedFilter {
  all('All', Icons.apps_rounded),
  popular('Popular', Icons.local_fire_department_rounded),
  latest('Latest', Icons.new_releases_rounded),
  recommended('Recommended', Icons.thumb_up_alt_rounded);

  const ExploreFeedFilter(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Supported sorting options for Explore guide lists.
enum GuideSortOption {
  popular('Most Popular', Icons.trending_up_rounded),
  latest('Newest First', Icons.schedule_rounded),
  quickest('Quickest Read', Icons.bolt_rounded),
  alphabetical('Title (A–Z)', Icons.sort_by_alpha_rounded);

  const GuideSortOption(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Returns a newly sorted copy of [guides].
  List<FormGuide> sort(List<FormGuide> guides) {
    final copy = List<FormGuide>.of(guides);
    switch (this) {
      case GuideSortOption.popular:
        copy.sort((a, b) => b.popularityScore.compareTo(a.popularityScore));
      case GuideSortOption.latest:
        copy.sort((a, b) => a.publishedDaysAgo.compareTo(b.publishedDaysAgo));
      case GuideSortOption.quickest:
        copy.sort((a, b) => a.readMinutes.compareTo(b.readMinutes));
      case GuideSortOption.alphabetical:
        copy.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
    }
    return copy;
  }
}
