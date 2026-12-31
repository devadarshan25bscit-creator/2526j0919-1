import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/dashboard/presentation/widgets/category_chip_card.dart';
import 'package:formly/features/dashboard/presentation/widgets/dashboard_greeting_banner.dart';
import 'package:formly/features/dashboard/presentation/widgets/featured_guide_card.dart';
import 'package:formly/features/dashboard/presentation/widgets/quick_actions_grid.dart';
import 'package:formly/features/dashboard/presentation/widgets/recent_guide_tile.dart';
import 'package:formly/features/forms/presentation/widgets/form_item_card.dart';
import 'package:formly/features/navigation/presentation/controllers/navigation_controller.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/app_text_field.dart';
import 'package:formly/shared/widgets/empty_state_view.dart';
import 'package:formly/shared/widgets/formly_logo.dart';

/// Main Formly dashboard combining greeting, search, quick actions,
/// popular categories, featured guides, and recently viewed guides.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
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

  void _showMyFormsSheet() {
    final formsController = AppScope.of(context).formsController;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: formsController,
          builder: (context, _) {
            final items = formsController.allItems;
            return SafeArea(
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.65,
                minChildSize: 0.4,
                maxChildSize: 0.9,
                builder: (context, scrollController) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSectionHeader(
                          title: 'My Forms',
                          subtitle: '${items.length} saved in your workspace',
                          trailing: FilledButton.icon(
                            onPressed: () {
                              Navigator.of(sheetContext).pop();
                              Navigator.of(this.context).pushNamed(
                                AppRouter.formEditor,
                              );
                            },
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('New'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Expanded(
                          child: items.isEmpty
                              ? EmptyStateView(
                                  icon: Icons.dynamic_form_outlined,
                                  title: 'No forms yet',
                                  message:
                                      'Create your first form to start collecting responses.',
                                  actionLabel: 'Create Form',
                                  onAction: () {
                                    Navigator.of(sheetContext).pop();
                                    Navigator.of(this.context).pushNamed(
                                      AppRouter.formEditor,
                                    );
                                  },
                                )
                              : ListView.separated(
                                  controller: scrollController,
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.lg,
                                  ),
                                  itemCount: items.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: AppSpacing.sm),
                                  itemBuilder: (context, index) {
                                    final item = items[index];
                                    return FormItemCard(
                                      item: item,
                                      onTap: () {
                                        Navigator.of(sheetContext).pop();
                                        Navigator.of(this.context).pushNamed(
                                          AppRouter.formEditor,
                                          arguments: item,
                                        );
                                      },
                                      onDelete: () {
                                        formsController.deleteForm(item.id);
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final dashboard = scope.dashboardController;
    final forms = scope.formsController;
    final auth = scope.authController;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([dashboard, forms, auth]),
      builder: (context, _) {
        final featured = dashboard.featuredGuides;
        final recent = dashboard.recentlyViewedGuides;
        final hasFilters =
            dashboard.searchQuery.isNotEmpty ||
            dashboard.selectedCategory != null;

        return AppScaffold(
          titleWidget: FormlyWordmark(
            subtitle: 'Dashboard',
            subtitleColor: palette.textTertiary,
            showShadow: true,
          ),
          actions: [
            IconButton.outlined(
              tooltip: 'Ask Formly Assistant',
              style: IconButton.styleFrom(
                side: BorderSide(color: palette.border),
                backgroundColor: colorScheme.surface,
              ),
              icon: const Icon(
                Icons.auto_awesome_outlined,
                size: AppSpacing.iconMd,
              ),
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRouter.assistant),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton.outlined(
              tooltip: 'Open search',
              style: IconButton.styleFrom(
                side: BorderSide(color: palette.border),
                backgroundColor: colorScheme.surface,
              ),
              icon: const Icon(Icons.search_rounded, size: AppSpacing.iconMd),
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRouter.search),
            ),
            const SizedBox(width: AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: IconButton.outlined(
                tooltip: 'Settings',
                style: IconButton.styleFrom(
                  side: BorderSide(color: palette.border),
                  backgroundColor: colorScheme.surface,
                ),
                icon: const Icon(Icons.tune_rounded, size: AppSpacing.iconMd),
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRouter.settings),
              ),
            ),
          ],
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRouter.formEditor),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Form'),
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.xs),
                    // 1. Greeting Banner
                    DashboardGreetingBanner(
                      user: auth.currentUser,
                      guideCount: dashboard.allGuides.length,
                      recentCount: recent.length,
                      formCount: forms.allItems.length,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // 2. Search Bar
                    AppTextField(
                      controller: _searchController,
                      hintText: 'Search guides, forms, or categories...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      onChanged: dashboard.setSearchQuery,
                      suffixIcon: dashboard.searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                dashboard.setSearchQuery('');
                              },
                            ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // 3. Quick Actions
                    const AppSectionHeader(
                      title: 'Quick actions',
                      subtitle: 'Jump straight into your common tasks',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    QuickActionsGrid(
                      actions: [
                        QuickActionItem(
                          label: 'New Form',
                          icon: Icons.add_box_outlined,
                          color: colorScheme.primary,
                          backgroundColor: colorScheme.primaryContainer,
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(AppRouter.formEditor),
                        ),
                        QuickActionItem(
                          label: 'My Forms',
                          icon: Icons.folder_outlined,
                          color: colorScheme.secondary,
                          backgroundColor: colorScheme.secondaryContainer,
                          onTap: _showMyFormsSheet,
                        ),
                        QuickActionItem(
                          label: 'All Guides',
                          icon: Icons.menu_book_outlined,
                          color: palette.success.foreground,
                          backgroundColor: palette.success.background,
                          onTap: () {
                            _searchController.clear();
                            dashboard.clearFilters();
                            scope.navigationController.selectTab(
                              AppTab.explore,
                            );
                          },
                        ),
                        QuickActionItem(
                          label: 'Settings',
                          icon: Icons.settings_outlined,
                          color: palette.warning.foreground,
                          backgroundColor: palette.warning.background,
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(AppRouter.settings),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // 4. Popular Categories
                    AppSectionHeader(
                      title: 'Popular categories',
                      subtitle: dashboard.selectedCategory == null
                          ? 'Tap a category to filter guides'
                          : 'Filtering by ${dashboard.selectedCategory!.label}',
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
                    const SizedBox(height: AppSpacing.lg),

                    // Empty search/filter state
                    if (!dashboard.hasResults && hasFilters)
                      EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'No matching guides',
                        message:
                            'Try another keyword or clear your selected category.',
                        actionLabel: 'Reset filters',
                        onAction: () {
                          _searchController.clear();
                          dashboard.clearFilters();
                        },
                      )
                    else ...[
                      // 5. Featured Guides
                      if (featured.isNotEmpty) ...[
                        AppSectionHeader(
                          title: 'Featured guides',
                          subtitle: 'Most helpful walkthroughs right now',
                          trailing: Text(
                            '${featured.length} guides',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: palette.textTertiary),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          height: 204 +
                              (MediaQuery.textScalerOf(context).scale(1.0) -
                                      1.0)
                                  .clamp(0.0, 0.6) *
                                  120,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            itemCount: featured.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final guide = featured[index];
                              return FeaturedGuideCard(
                                guide: guide,
                                onTap: () => _openGuide(guide),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],

                      // 6. Recently Viewed Guides
                      AppSectionHeader(
                        title: 'Recently viewed guides',
                        subtitle: recent.isEmpty
                            ? 'Guides you open will appear here'
                            : 'Pick up right where you left off',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
              if (recent.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: 104),
                  sliver: SliverList.separated(
                    itemCount: recent.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final guide = recent[index];
                      return RecentGuideTile(
                        guide: guide,
                        onTap: () => _openGuide(guide),
                      );
                    },
                  ),
                )
              else
                const SliverToBoxAdapter(
                  child: SizedBox(height: 96),
                ),
            ],
          ),
        );
      },
    );
  }
}
