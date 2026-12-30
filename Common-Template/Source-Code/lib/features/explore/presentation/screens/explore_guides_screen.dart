import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/dashboard/presentation/widgets/category_chip_card.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/app_text_field.dart';
import 'package:formly/shared/widgets/empty_state_view.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Explore tab for browsing, searching, filtering, and bookmarking all Formly guides.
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
    final dashboard = AppScope.of(context).dashboardController;
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: dashboard,
      builder: (context, _) {
        final guides = dashboard.filteredGuides;
        return AppScaffold(
          title: 'Explore Guides',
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
                    const SizedBox(height: AppSpacing.md),
                    AppSectionHeader(
                      title: 'Categories',
                      trailing: dashboard.selectedCategory == null
                          ? null
                          : TextButton(
                              onPressed: () {
                                dashboard.clearFilters();
                                _searchController.clear();
                              },
                              child: const Text('Clear'),
                            ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: Row(
                        children: [
                          for (final category in GuideCategory.values) ...[
                            CategoryChipCard(
                              category: category,
                              guideCount: dashboard.countForCategory(category),
                              selected: dashboard.selectedCategory == category,
                              onTap: () => dashboard.toggleCategory(category),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppSectionHeader(
                      title: 'All guides',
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
                      final tone = guide.category.toneFor(palette);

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
                                  tooltip: saved ? 'Remove bookmark' : 'Save guide',
                                  icon: Icon(
                                    saved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_outline_rounded,
                                    color: saved
                                        ? Theme.of(context).colorScheme.primary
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
