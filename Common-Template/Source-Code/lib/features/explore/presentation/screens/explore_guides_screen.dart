import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/explore/presentation/widgets/category_browse_card.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/app_text_field.dart';
import 'package:formly/shared/widgets/empty_state_view.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Explore tab showcasing categorized form guides across Government, Education,
/// Employment, Banking, Certificates, and Personal Documents.
class ExploreGuidesScreen extends StatefulWidget {
  const ExploreGuidesScreen({super.key});

  @override
  State<ExploreGuidesScreen> createState() => _ExploreGuidesScreenState();
}

class _ExploreGuidesScreenState extends State<ExploreGuidesScreen> {
  final TextEditingController _searchController = TextEditingController();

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dashboard = AppScope.of(context).dashboardController;
    final palette = FormlyPalette.of(context);
    final textTheme = theme.textTheme;

    return ListenableBuilder(
      listenable: dashboard,
      builder: (context, _) {
        final guides = dashboard.filteredGuides;
        const categories = GuideCategory.values;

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
                    AppTextField(
                      controller: _searchController,
                      hintText: 'Search all form guides...',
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
                    const SizedBox(height: AppSpacing.lg),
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
                    // 2-column responsive grid of categorized guide cards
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
                    AppSectionHeader(
                      title: dashboard.selectedCategory?.label ?? 'All guides',
                      subtitle: '${guides.length} available',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
              if (guides.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateView(
                    icon: Icons.explore_off_outlined,
                    title: 'No guides found',
                    message: 'Try a different keyword or reset the category.',
                    actionLabel: 'Reset filters',
                    onAction: () {
                      _searchController.clear();
                      dashboard.clearFilters();
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  sliver: SliverList.separated(
                    itemCount: guides.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final guide = guides[index];
                      final saved = dashboard.isSaved(guide.id);
                      final tone = guide.category.toneFor(
                        palette,
                        isDark: isDark,
                      );

                      return AppCard(
                        onTap: () => _openGuide(guide),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                AppIconBadge(
                                  icon: guide.category.icon,
                                  color: tone.foreground,
                                  backgroundColor: tone.background,
                                  size: 42,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        guide.title,
                                        style: textTheme.titleSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '${guide.readMinutes} min read • ${guide.difficulty}',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: palette.textTertiary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: saved
                                      ? 'Remove bookmark'
                                      : 'Save guide',
                                  icon: Icon(
                                    saved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_outline_rounded,
                                    color: saved
                                        ? theme.colorScheme.primary
                                        : palette.textTertiary,
                                  ),
                                  onPressed: () =>
                                      dashboard.toggleSaved(guide.id),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs + 2),
                            Text(
                              guide.subtitle,
                              style: textTheme.bodyMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppSpacing.xs + 2),
                            StatusBadge(
                              label: guide.category.label,
                              color: tone.foreground,
                              backgroundColor: tone.background,
                              icon: guide.category.icon,
                            ),
                          ],
                        ),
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
