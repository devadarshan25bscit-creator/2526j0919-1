import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/explore/domain/explore_models.dart';
import 'package:formly/features/explore/presentation/widgets/category_browse_card.dart';
import 'package:formly/features/explore/presentation/widgets/explore_guide_card.dart';
import 'package:formly/features/explore/presentation/widgets/explore_sort_sheet.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/app_text_field.dart';
import 'package:formly/shared/widgets/empty_state_view.dart';

/// Explore screen showcasing popular, latest, and recommended guides with
/// category filter cards, sorting sheet, and clean bookmarkable card layouts.
class ExploreGuidesScreen extends StatefulWidget {
  const ExploreGuidesScreen({super.key});

  @override
  State<ExploreGuidesScreen> createState() => _ExploreGuidesScreenState();
}

class _ExploreGuidesScreenState extends State<ExploreGuidesScreen> {
  final TextEditingController _searchController = TextEditingController();
  ExploreFeedFilter _feedFilter = ExploreFeedFilter.all;
  GuideSortOption _sortOption = GuideSortOption.popular;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openGuide(FormGuide guide) async {
    AppScope.of(context).dashboardController.markGuideViewed(guide.id);
    await Navigator.of(context).pushNamed(
      AppRouter.guideDetail,
      arguments: guide,
    );
  }

  Future<void> _openSortSheet() async {
    final selected = await showExploreSortSheet(
      context: context,
      currentOption: _sortOption,
    );
    if (selected != null && mounted) {
      setState(() => _sortOption = selected);
    }
  }

  List<FormGuide> _applyFeedAndSort(List<FormGuide> base) {
    final filtered = switch (_feedFilter) {
      ExploreFeedFilter.all => base,
      ExploreFeedFilter.popular =>
        base.where((g) => g.popularityScore >= 88).toList(),
      ExploreFeedFilter.latest =>
        base.where((g) => g.publishedDaysAgo <= 3).toList(),
      ExploreFeedFilter.recommended =>
        base.where((g) => g.isRecommended).toList(),
    };

    final effectiveSort = switch (_feedFilter) {
      ExploreFeedFilter.latest => GuideSortOption.latest,
      _ => _sortOption,
    };
    return effectiveSort.sort(filtered);
  }

  String? _highlightTagFor(FormGuide guide) {
    if (_feedFilter == ExploreFeedFilter.popular || guide.popularityScore >= 94) {
      return '${guide.popularityScore}% helpful';
    }
    if (guide.publishedDaysAgo <= 1) {
      return 'New';
    }
    if (guide.isRecommended) {
      return 'Recommended';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dashboard = AppScope.of(context).dashboardController;
    final palette = FormlyPalette.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: dashboard,
      builder: (context, _) {
        final baseGuides = dashboard.filteredGuides;
        final displayedGuides = _applyFeedAndSort(baseGuides);
        const categories = GuideCategory.values;

        final showCuratedSections =
            _feedFilter == ExploreFeedFilter.all &&
            dashboard.selectedCategory == null &&
            dashboard.searchQuery.trim().isEmpty;

        final popularGuides = GuideSortOption.popular
            .sort(baseGuides)
            .take(5)
            .toList(growable: false);
        final recommendedGuides = GuideSortOption.popular
            .sort(baseGuides.where((g) => g.isRecommended).toList())
            .take(4)
            .toList(growable: false);
        final latestGuides = GuideSortOption.latest
            .sort(baseGuides)
            .toList(growable: false);

        return AppScaffold(
          title: 'Explore Guides',
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: IconButton(
                tooltip: 'Open full search',
                icon: const Icon(Icons.manage_search_rounded),
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRouter.search),
              ),
            ),
          ],
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.xs),
                    // Search bar
                    AppTextField(
                      controller: _searchController,
                      hintText: 'Search guides, categories, or keywords...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      onChanged: dashboard.setSearchQuery,
                      suffixIcon: dashboard.searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear explore search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                dashboard.setSearchQuery('');
                              },
                            ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Feed tabs (All, Popular, Latest, Recommended) + Sort pill
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final tab in ExploreFeedFilter.values) ...[
                            ChoiceChip(
                              avatar: Icon(
                                tab.icon,
                                size: 16,
                                color: _feedFilter == tab
                                    ? colorScheme.onPrimaryContainer
                                    : palette.textTertiary,
                              ),
                              label: Text(tab.label),
                              selected: _feedFilter == tab,
                              onSelected: (_) {
                                setState(() {
                                  _feedFilter = tab;
                                  if (tab == ExploreFeedFilter.latest) {
                                    _sortOption = GuideSortOption.latest;
                                  } else if (tab == ExploreFeedFilter.popular) {
                                    _sortOption = GuideSortOption.popular;
                                  }
                                });
                              },
                            ),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                          ActionChip(
                            avatar: Icon(
                              Icons.sort_rounded,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                            label: Text(_sortOption.label),
                            onPressed: _openSortSheet,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Category filter grid
                    AppSectionHeader(
                      title: 'Browse by category',
                      subtitle: dashboard.selectedCategory == null
                          ? 'Choose a category to filter guides'
                          : 'Showing ${dashboard.selectedCategory!.label} guides',
                      trailing: dashboard.selectedCategory == null
                          ? null
                          : TextButton(
                              onPressed: () {
                                dashboard.clearFilters();
                                _searchController.clear();
                              },
                              child: const Text('Show all'),
                            ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const spacing = AppSpacing.sm;
                        final cardWidth = (constraints.maxWidth - spacing) / 2;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final category in categories)
                              SizedBox(
                                width: cardWidth,
                                child: CategoryBrowseCard(
                                  category: category,
                                  guideCount: dashboard.countForCategory(
                                    category,
                                  ),
                                  selected:
                                      dashboard.selectedCategory == category,
                                  onTap: () =>
                                      dashboard.toggleCategory(category),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Curated sections in default All view
                    if (showCuratedSections) ...[
                      AppSectionHeader(
                        title: 'Popular guides',
                        subtitle: 'Most helpful walkthroughs this week',
                        trailing: TextButton(
                          onPressed: () => setState(
                            () => _feedFilter = ExploreFeedFilter.popular,
                          ),
                          child: const Text('See all'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        height: 204,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          itemCount: popularGuides.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final guide = popularGuides[index];
                            return SizedBox(
                              width: 280,
                              child: ExploreGuideCard(
                                guide: guide,
                                compact: true,
                                isSaved: dashboard.isSaved(guide.id),
                                highlightTag:
                                    '${guide.popularityScore}% helpful',
                                onTap: () => _openGuide(guide),
                                onToggleSaved: () =>
                                    dashboard.toggleSaved(guide.id),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppSectionHeader(
                        title: 'Recommended for you',
                        subtitle: 'Essential guides picked for clarity',
                        trailing: TextButton(
                          onPressed: () => setState(
                            () => _feedFilter = ExploreFeedFilter.recommended,
                          ),
                          child: const Text('See all'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final guide in recommendedGuides.take(3)) ...[
                        ExploreGuideCard(
                          guide: guide,
                          isSaved: dashboard.isSaved(guide.id),
                          highlightTag: 'Recommended',
                          onTap: () => _openGuide(guide),
                          onToggleSaved: () => dashboard.toggleSaved(guide.id),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      AppSectionHeader(
                        title: 'Latest guides',
                        subtitle: 'Recently added and updated walkthroughs',
                        trailing: Text(
                          '${latestGuides.length} total',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.textTertiary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ] else ...[
                      AppSectionHeader(
                        title: dashboard.selectedCategory?.label ??
                            '${_feedFilter.label} guides',
                        subtitle:
                            '${displayedGuides.length} available • ${_sortOption.label}',
                        trailing: TextButton.icon(
                          onPressed: _openSortSheet,
                          icon: const Icon(Icons.sort_rounded, size: 16),
                          label: const Text('Sort'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
              if ((showCuratedSections ? latestGuides : displayedGuides)
                  .isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateView(
                    icon: Icons.explore_off_outlined,
                    title: 'No guides found',
                    message:
                        'Try a different keyword, feed tab, or reset the category.',
                    actionLabel: 'Reset filters',
                    onAction: () {
                      _searchController.clear();
                      dashboard.clearFilters();
                      setState(() {
                        _feedFilter = ExploreFeedFilter.all;
                        _sortOption = GuideSortOption.popular;
                      });
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  sliver: SliverList.separated(
                    itemCount: showCuratedSections
                        ? latestGuides.length
                        : displayedGuides.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final list = showCuratedSections
                          ? latestGuides
                          : displayedGuides;
                      final guide = list[index];
                      return ExploreGuideCard(
                        guide: guide,
                        isSaved: dashboard.isSaved(guide.id),
                        highlightTag: showCuratedSections
                            ? (guide.publishedDaysAgo <= 2 ? 'New' : null)
                            : _highlightTagFor(guide),
                        onTap: () => _openGuide(guide),
                        onToggleSaved: () => dashboard.toggleSaved(guide.id),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
