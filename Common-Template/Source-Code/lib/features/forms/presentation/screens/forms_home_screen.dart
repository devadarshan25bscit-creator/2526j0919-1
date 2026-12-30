import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/forms/domain/form_item.dart';
import 'package:formly/features/forms/presentation/widgets/form_item_card.dart';
import 'package:formly/features/forms/presentation/widgets/summary_stat_tile.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/app_text_field.dart';
import 'package:formly/shared/widgets/empty_state_view.dart';
import 'package:formly/shared/widgets/formly_logo.dart';

/// Primary dashboard screen showcasing Formly's blue, white, and indigo design system.
class FormsHomeScreen extends StatefulWidget {
  const FormsHomeScreen({super.key});

  @override
  State<FormsHomeScreen> createState() => _FormsHomeScreenState();
}

class _FormsHomeScreenState extends State<FormsHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor([FormItem? item]) async {
    await Navigator.of(context).pushNamed(
      AppRouter.formEditor,
      arguments: item,
    );
  }

  void _confirmDelete(FormItem item) {
    final controller = AppScope.of(context).formsController;
    controller.deleteForm(item.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted "${item.title}"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final controller = scope.formsController;
    final auth = scope.authController;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([controller, auth]),
      builder: (context, _) {
        final items = controller.filteredItems;
        final user = auth.currentUser;
        final heroTitle = user == null
            ? 'Form Workspace'
            : 'Welcome, ${user.firstName}';

        return AppScaffold(
          titleWidget: FormlyWordmark(
            subtitle: 'Workspace',
            subtitleColor: palette.textTertiary,
            showShadow: true,
          ),
          actions: [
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
            onPressed: _openEditor,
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
                    AppCard(
                      variant: AppCardVariant.gradient,
                      borderRadius: AppSpacing.radiusXl,
                      padding: const EdgeInsets.all(AppSpacing.md + 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      heroTitle,
                                      style: textTheme.titleLarge?.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                    if (user?.isGuest ?? false) ...[
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.2,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusPill,
                                          ),
                                        ),
                                        child: Text(
                                          'Guest session',
                                          style: textTheme.labelSmall?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 2),
                                    Text(
                                      AppConstants.appTagline,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.88,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Colors.white,
                                  size: AppSpacing.iconMd,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: SummaryStatTile(
                                  label: 'Total forms',
                                  value: '${controller.allItems.length}',
                                  icon: Icons.description_outlined,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs + 2),
                              Expanded(
                                child: SummaryStatTile(
                                  label: 'Active',
                                  value: '${controller.activeCount}',
                                  icon: Icons.check_circle_outline_rounded,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs + 2),
                              Expanded(
                                child: SummaryStatTile(
                                  label: 'Responses',
                                  value: '${controller.totalResponses}',
                                  icon: Icons.inbox_outlined,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _searchController,
                      hintText: 'Search forms by title or description...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      onChanged: controller.setSearchQuery,
                      suffixIcon: controller.searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                controller.setSearchQuery('');
                              },
                            ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            avatar: const Icon(
                              Icons.apps_rounded,
                              size: 16,
                            ),
                            selected: controller.selectedStatus == null,
                            onSelected: (_) => controller.setStatusFilter(null),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          for (final status in FormStatus.values) ...[
                            FilterChip(
                              label: Text(status.label),
                              avatar: Icon(status.icon, size: 16),
                              selected: controller.selectedStatus == status,
                              onSelected: (_) =>
                                  controller.setStatusFilter(status),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppSectionHeader(
                      title: 'Your forms',
                      subtitle: '${items.length} shown',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateView(
                    icon: Icons.dynamic_form_rounded,
                    title: controller.allItems.isEmpty
                        ? 'No forms yet'
                        : 'No matching forms',
                    message: controller.allItems.isEmpty
                        ? 'Create your first form to start collecting responses.'
                        : 'Try adjusting your search query or status filter.',
                    actionLabel: controller.allItems.isEmpty
                        ? 'Create Form'
                        : null,
                    onAction: controller.allItems.isEmpty ? _openEditor : null,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: 104),
                  sliver: SliverList.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm + 2),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return FormItemCard(
                        item: item,
                        onTap: () => _openEditor(item),
                        onDelete: () => _confirmDelete(item),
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
