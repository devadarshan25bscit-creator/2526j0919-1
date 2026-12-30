import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/dashboard/presentation/widgets/recent_guide_tile.dart';
import 'package:formly/features/navigation/presentation/controllers/navigation_controller.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/empty_state_view.dart';
import 'package:formly/shared/widgets/status_badge.dart';

enum _SavedTab { bookmarks, checklists, recent }

/// Saved hub organizing bookmarked guides, saved document checklists,
/// and recently viewed guides—all persisted locally on device.
class SavedGuidesScreen extends StatefulWidget {
  const SavedGuidesScreen({super.key});

  @override
  State<SavedGuidesScreen> createState() => _SavedGuidesScreenState();
}

class _SavedGuidesScreenState extends State<SavedGuidesScreen> {
  _SavedTab _activeTab = _SavedTab.bookmarks;

  Future<void> _openGuide(FormGuide guide) async {
    AppScope.of(context).dashboardController.markGuideViewed(guide.id);
    await Navigator.of(context).pushNamed(
      AppRouter.guideDetail,
      arguments: guide,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final dashboard = scope.dashboardController;
    final checklist = scope.documentChecklistController;
    final progress = scope.guideProgressController;
    final palette = FormlyPalette.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([dashboard, checklist, progress]),
      builder: (context, _) {
        final saved = dashboard.savedGuides;
        final recent = dashboard.allRecentlyViewedGuides;
        final activeChecklistIds = {
          ...checklist.activeGuideIds,
          ...progress.activeGuideIds,
        };
        final savedChecklists = dashboard.allGuides
            .where((g) => activeChecklistIds.contains(g.id))
            .toList(growable: false);

        return AppScaffold(
          title: 'Saved Guides',
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: StatusBadge(
                label: 'On device',
                color: palette.success.foreground,
                backgroundColor: palette.success.background,
                icon: Icons.offline_pin_outlined,
              ),
            ),
          ],
          body: Column(
            children: [
              const SizedBox(height: AppSpacing.xs),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      avatar: const Icon(Icons.bookmark_rounded, size: 16),
                      label: Text('Bookmarks (${saved.length})'),
                      selected: _activeTab == _SavedTab.bookmarks,
                      onSelected: (_) =>
                          setState(() => _activeTab = _SavedTab.bookmarks),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    ChoiceChip(
                      avatar: const Icon(Icons.checklist_rounded, size: 16),
                      label: Text('Checklists (${savedChecklists.length})'),
                      selected: _activeTab == _SavedTab.checklists,
                      onSelected: (_) =>
                          setState(() => _activeTab = _SavedTab.checklists),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    ChoiceChip(
                      avatar: const Icon(Icons.history_rounded, size: 16),
                      label: Text('Recent (${recent.length})'),
                      selected: _activeTab == _SavedTab.recent,
                      onSelected: (_) =>
                          setState(() => _activeTab = _SavedTab.recent),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: switch (_activeTab) {
                  _SavedTab.bookmarks =>
                    saved.isEmpty
                        ? EmptyStateView(
                            icon: Icons.bookmark_outline_rounded,
                            title: 'No saved guides yet',
                            message:
                                'Tap the bookmark icon on any guide in Explore to keep it handy here.',
                            actionLabel: 'Browse Guides',
                            onAction: () => scope.navigationController
                                .selectTab(AppTab.explore),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xl,
                            ),
                            itemCount: saved.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final guide = saved[index];
                              final tone = guide.category.toneFor(
                                palette,
                                isDark: isDark,
                              );
                              return AppCard(
                                onTap: () => _openGuide(guide),
                                child: Row(
                                  children: [
                                    AppIconBadge(
                                      icon: guide.category.icon,
                                      color: tone.foreground,
                                      backgroundColor: tone.background,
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
                                          const SizedBox(height: 3),
                                          Wrap(
                                            spacing: AppSpacing.xs,
                                            runSpacing: 4,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              StatusBadge(
                                                label: guide.category.label,
                                                color: tone.foreground,
                                                backgroundColor:
                                                    tone.background,
                                              ),
                                              Text(
                                                '${guide.readMinutes} min read',
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color:
                                                          palette.textTertiary,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove saved guide',
                                      icon: Icon(
                                        Icons.bookmark_rounded,
                                        color: colorScheme.primary,
                                      ),
                                      onPressed: () =>
                                          dashboard.toggleSaved(guide.id),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  _SavedTab.checklists =>
                    savedChecklists.isEmpty
                        ? EmptyStateView(
                            icon: Icons.checklist_rounded,
                            title: 'No saved checklists yet',
                            message:
                                'Open any guide and mark documents Ready, Missing, or N/A to save progress automatically.',
                            actionLabel: 'Browse Guides',
                            onAction: () => scope.navigationController
                                .selectTab(AppTab.explore),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xl,
                            ),
                            itemCount: savedChecklists.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final guide = savedChecklists[index];
                              final tone = guide.category.toneFor(
                                palette,
                                isDark: isDark,
                              );
                              final ready = checklist.readyCount(guide.id);
                              final missing = checklist.missingCount(guide.id);
                              final stepsDone = progress.completedCount(
                                guide.id,
                              );
                              final docFraction = checklist.progressFor(
                                guide.id,
                                guide.checklist.length,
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
                                          size: 40,
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Text(
                                            guide.title,
                                            style: textTheme.titleSmall,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          color: palette.textTertiary,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusPill,
                                      ),
                                      child: LinearProgressIndicator(
                                        value: docFraction,
                                        minHeight: 5,
                                        backgroundColor: palette.surfaceMuted,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xs + 2),
                                    Wrap(
                                      spacing: AppSpacing.xs,
                                      runSpacing: 4,
                                      children: [
                                        StatusBadge(
                                          label: '$ready Ready',
                                          color: palette.success.foreground,
                                          backgroundColor:
                                              palette.success.background,
                                        ),
                                        StatusBadge(
                                          label: '$missing Missing',
                                          color: palette.danger.foreground,
                                          backgroundColor:
                                              palette.danger.background,
                                        ),
                                        StatusBadge(
                                          label:
                                              '$stepsDone/${guide.keySteps.length} steps',
                                          color: colorScheme.primary,
                                          backgroundColor:
                                              colorScheme.primaryContainer,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  _SavedTab.recent =>
                    recent.isEmpty
                        ? EmptyStateView(
                            icon: Icons.history_rounded,
                            title: 'No recently viewed guides',
                            message:
                                'Guides you open will be saved here for quick access.',
                            actionLabel: 'Browse Guides',
                            onAction: () => scope.navigationController
                                .selectTab(AppTab.explore),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xl,
                            ),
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
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
