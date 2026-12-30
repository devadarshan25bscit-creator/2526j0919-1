import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/navigation/presentation/controllers/navigation_controller.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/empty_state_view.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Saved tab showing all guides bookmarked by the user for quick offline review.
class SavedGuidesScreen extends StatelessWidget {
  const SavedGuidesScreen({super.key});

  Future<void> _openGuide(BuildContext context, FormGuide guide) async {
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
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: dashboard,
      builder: (context, _) {
        final saved = dashboard.savedGuides;

        return AppScaffold(
          title: 'Saved Guides',
          body: saved.isEmpty
              ? EmptyStateView(
                  icon: Icons.bookmark_outline_rounded,
                  title: 'No saved guides yet',
                  message:
                      'Tap the bookmark icon on any guide in Explore to keep it handy here.',
                  actionLabel: 'Browse Guides',
                  onAction: () =>
                      scope.navigationController.selectTab(AppTab.explore),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  itemCount: saved.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final guide = saved[index];
                    final tone = guide.category.toneFor(
                      palette,
                      isDark: Theme.of(context).brightness == Brightness.dark,
                    );

                    return AppCard(
                      onTap: () => _openGuide(context, guide),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StatusBadge(
                                      label: guide.category.label,
                                      color: tone.foreground,
                                      backgroundColor: tone.background,
                                    ),
                                    Text(
                                      '${guide.readMinutes} min read',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: palette.textTertiary,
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
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            onPressed: () => dashboard.toggleSaved(guide.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
