import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/forms/domain/form_item.dart';
import 'package:formly/features/forms/presentation/widgets/form_item_card.dart';
import 'package:formly/features/search/presentation/controllers/formly_search_controller.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Instant search experience across form guide names, categories, keywords,
/// document checklists, and user-created forms—with suggestions, recent
/// searches, and helpful recovery empty states.
class FormlySearchScreen extends StatefulWidget {
  const FormlySearchScreen({
    super.key,
    this.initialQuery,
  });

  final String? initialQuery;

  @override
  State<FormlySearchScreen> createState() => _FormlySearchScreenState();
}

class _FormlySearchScreenState extends State<FormlySearchScreen> {
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuery?.trim() ?? '';
    if (initial.isNotEmpty) {
      _inputController.text = initial;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final search = AppScope.of(context).searchController;
      if (initial.isNotEmpty) {
        search.setQuery(initial);
      } else if (search.query.isNotEmpty) {
        _inputController.text = search.query;
      }
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _applyTerm(String term) {
    final search = AppScope.of(context).searchController;
    _inputController
      ..text = term
      ..selection = TextSelection.collapsed(offset: term.length);
    search.applySearchTerm(term);
  }

  void _clearSearch() {
    _inputController.clear();
    AppScope.of(context).searchController.clearQuery();
  }

  Future<void> _openGuide(FormGuide guide) async {
    final scope = AppScope.of(context);
    final currentQuery = _inputController.text.trim();
    if (currentQuery.isNotEmpty) {
      scope.searchController.recordSearch(currentQuery);
    }
    scope.dashboardController.markGuideViewed(guide.id);
    await Navigator.of(context).pushNamed(
      AppRouter.guideDetail,
      arguments: guide,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final search = scope.searchController;
    final dashboard = scope.dashboardController;
    final forms = scope.formsController;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final palette = FormlyPalette.of(context);
    final textTheme = theme.textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([search, dashboard, forms]),
      builder: (context, _) {
        final query = search.query.trim();
        final guideMatches = search.searchGuides(dashboard.allGuides);
        final formMatches = search.searchForms(forms.allItems);
        final suggestions = search.suggestionsFor(dashboard.allGuides);
        final recents = search.recentSearches;

        return AppScaffold(
          title: 'Search',
          body: Column(
            children: [
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _inputController,
                focusNode: _focusNode,
                textInputAction: TextInputAction.search,
                onChanged: search.setQuery,
                onSubmitted: (value) => search.recordSearch(value),
                style: textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'Search forms, categories, or keywords...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: _clearSearch,
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: query.isEmpty
                    ? _buildDiscoveryView(
                        context: context,
                        recents: recents,
                        suggestions: suggestions,
                        onTapTerm: _applyTerm,
                        onRemoveRecent: search.removeRecent,
                        onClearRecent: search.clearRecent,
                      )
                    : _buildResultsView(
                        context: context,
                        query: query,
                        guideMatches: guideMatches,
                        formMatches: formMatches,
                        suggestions: suggestions,
                        isDark: isDark,
                        palette: palette,
                        colorScheme: colorScheme,
                        textTheme: textTheme,
                        dashboardSaved: dashboard.isSaved,
                        onToggleSaved: dashboard.toggleSaved,
                        onDeleteForm: forms.deleteForm,
                        onTapTerm: _applyTerm,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDiscoveryView({
    required BuildContext context,
    required List<String> recents,
    required List<String> suggestions,
    required ValueChanged<String> onTapTerm,
    required ValueChanged<String> onRemoveRecent,
    required VoidCallback onClearRecent,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.only(
        top: AppSpacing.sm,
        bottom: AppSpacing.xl,
      ),
      children: [
        AppSectionHeader(
          title: 'Recent searches',
          subtitle: recents.isEmpty ? 'Your recent queries appear here' : null,
          trailing: recents.isEmpty
              ? null
              : TextButton(
                  onPressed: onClearRecent,
                  child: const Text('Clear all'),
                ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (recents.isEmpty)
          AppCard(
            variant: AppCardVariant.tonal,
            child: Row(
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: palette.textTertiary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'No recent searches yet. Try a suggestion below.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          )
        else
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final term in recents)
                InputChip(
                  avatar: const Icon(Icons.history_rounded, size: 16),
                  label: Text(term),
                  onPressed: () => onTapTerm(term),
                  onDeleted: () => onRemoveRecent(term),
                  deleteButtonTooltipMessage: 'Remove $term',
                ),
            ],
          ),
        const SizedBox(height: AppSpacing.lg),
        const AppSectionHeader(
          title: 'Search suggestions',
          subtitle: 'Popular form keywords and topics',
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final term in suggestions)
              ActionChip(
                avatar: Icon(
                  Icons.auto_awesome_rounded,
                  size: 15,
                  color: colorScheme.primary,
                ),
                label: Text(term),
                onPressed: () => onTapTerm(term),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const AppSectionHeader(
          title: 'Browse categories',
          subtitle: 'Jump straight into a topic',
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final category in GuideCategory.values)
              Builder(
                builder: (context) {
                  final tone = category.toneFor(palette, isDark: isDark);
                  return ActionChip(
                    avatar: Icon(
                      category.icon,
                      size: 16,
                      color: tone.foreground,
                    ),
                    backgroundColor: tone.background,
                    side: BorderSide(
                      color: tone.foreground.withValues(alpha: 0.25),
                    ),
                    label: Text(
                      category.label,
                      style: TextStyle(color: tone.foreground),
                    ),
                    onPressed: () => onTapTerm(category.label),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildResultsView({
    required BuildContext context,
    required String query,
    required List<GuideSearchMatch> guideMatches,
    required List<FormItem> formMatches,
    required List<String> suggestions,
    required bool isDark,
    required FormlyPalette palette,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required bool Function(String id) dashboardSaved,
    required void Function(String id) onToggleSaved,
    required void Function(String id) onDeleteForm,
    required ValueChanged<String> onTapTerm,
  }) {
    final total = guideMatches.length + formMatches.length;

    if (total == 0) {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: AppCard(
          variant: AppCardVariant.tonal,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIconBadge(
                icon: Icons.search_off_rounded,
                size: 64,
                iconSize: AppSpacing.iconXl,
                borderRadius: AppSpacing.radiusLg,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No results for "$query"',
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Try checking the spelling, using a broader keyword like '
                '"passport" or "kyc", or picking a suggestion below.',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final suggestion
                      in FormlySearchController.popularSuggestions.take(5))
                    ActionChip(
                      label: Text(suggestion),
                      onPressed: () => onTapTerm(suggestion),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Clear search',
                icon: Icons.refresh_rounded,
                onPressed: _clearSearch,
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(
        top: AppSpacing.xs,
        bottom: AppSpacing.xl,
      ),
      children: [
        if (suggestions.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final term in suggestions) ...[
                  ActionChip(
                    avatar: const Icon(Icons.search_rounded, size: 14),
                    label: Text(term),
                    onPressed: () => onTapTerm(term),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (guideMatches.isNotEmpty) ...[
          AppSectionHeader(
            title: 'Form guides',
            subtitle:
                '${guideMatches.length} ${guideMatches.length == 1 ? 'match' : 'matches'}',
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final match in guideMatches) ...[
            Builder(
              builder: (context) {
                final guide = match.guide;
                final tone = guide.category.toneFor(palette, isDark: isDark);
                final saved = dashboardSaved(guide.id);
                return AppCard(
                  onTap: () => _openGuide(guide),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              guide.title,
                              style: textTheme.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              guide.subtitle,
                              style: textTheme.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: 4,
                              children: [
                                StatusBadge(
                                  label: guide.category.label,
                                  color: tone.foreground,
                                  backgroundColor: tone.background,
                                ),
                                if (match.matchedKeyword != null &&
                                    match.matchedKeyword !=
                                        guide.category.label)
                                  StatusBadge(
                                    label: 'Keyword: ${match.matchedKeyword}',
                                    color: colorScheme.primary,
                                    backgroundColor:
                                        colorScheme.primaryContainer,
                                  ),
                              ],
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
                              ? colorScheme.primary
                              : palette.textTertiary,
                        ),
                        onPressed: () => onToggleSaved(guide.id),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
        if (formMatches.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          AppSectionHeader(
            title: 'My forms',
            subtitle:
                '${formMatches.length} ${formMatches.length == 1 ? 'match' : 'matches'}',
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final item in formMatches) ...[
            FormItemCard(
              item: item,
              onTap: () {
                final scope = AppScope.of(context);
                scope.searchController.recordSearch(query);
                Navigator.of(context).pushNamed(
                  AppRouter.formEditor,
                  arguments: item,
                );
              },
              onDelete: () => onDeleteForm(item.id),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ],
    );
  }
}
