import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/dashboard/presentation/widgets/guide_detail_sections.dart';
import 'package:formly/features/reminders/presentation/widgets/add_reminder_sheet.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Comprehensive guide detail page covering form purpose, eligibility,
/// tri-state required documents checklist (Ready / Missing / N/A), fees,
/// deadlines, official links, and interactive application instructions.
class GuideDetailScreen extends StatelessWidget {
  const GuideDetailScreen({
    super.key,
    required this.guide,
  });

  final FormGuide guide;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final scope = AppScope.of(context);
    final dashboard = scope.dashboardController;
    final progress = scope.guideProgressController;
    final checklist = scope.documentChecklistController;

    return ListenableBuilder(
      listenable: Listenable.merge([dashboard, progress]),
      builder: (context, _) {
        final saved = dashboard.isSaved(guide.id);
        final completedSteps = progress.completedStepsFor(guide.id);
        final allDone = progress.isGuideCompleted(
          guide.id,
          guide.keySteps.length,
        );
        final nextStep = progress.nextPendingStep(
          guide.id,
          guide.keySteps.length,
        );
        final ctaLabel = allDone
            ? 'Review Completed Guide'
            : (completedSteps.isEmpty
                  ? 'Start Step-by-Step Guide'
                  : 'Continue Step ${nextStep + 1}');

        return AppScaffold(
          title: 'Guide Details',
          actions: [
            IconButton(
              tooltip: 'Ask about this guide',
              icon: const Icon(Icons.auto_awesome_outlined),
              onPressed: () => Navigator.of(context).pushNamed(
                AppRouter.assistant,
                arguments: guide,
              ),
            ),
            IconButton(
              tooltip: 'Add reminder',
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () => showAddReminderSheet(
                context: context,
                initialTitle: 'Follow up: ${guide.title}',
                guideId: guide.id,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: IconButton(
                tooltip: saved ? 'Remove bookmark' : 'Save guide',
                icon: Icon(
                  saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: saved ? colorScheme.primary : null,
                ),
                onPressed: () => dashboard.toggleSaved(guide.id),
              ),
            ),
          ],
          body: ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              // Branded hero overview
              AppCard(
                variant: AppCardVariant.gradient,
                borderRadius: AppSpacing.radiusXl,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppIconBadge(
                      icon: guide.category.icon,
                      color: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      size: 48,
                      iconSize: AppSpacing.iconLg,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      guide.title,
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      guide.subtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        StatusBadge(
                          label: guide.category.label,
                          color: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.18),
                        ),
                        StatusBadge(
                          label: '${guide.readMinutes} min read',
                          color: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.18),
                          icon: Icons.schedule_rounded,
                        ),
                        StatusBadge(
                          label: guide.difficulty,
                          color: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.18),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (guide.purpose.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                GuidePurposeSection(purpose: guide.purpose),
              ],

              if (guide.eligibility.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                GuideEligibilitySection(items: guide.eligibility),
              ],

              const SizedBox(height: AppSpacing.lg),
              GuideDocumentsSection(
                guideId: guide.id,
                documents: guide.checklist,
                controller: checklist,
              ),

              if (guide.sampleFields.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                GuideSampleFieldsSection(fields: guide.sampleFields),
              ],

              const SizedBox(height: AppSpacing.lg),
              GuideFeesAndDeadlinesSection(
                feeSummary: guide.feeSummary,
                deadlineInfo: guide.deadlineInfo,
              ),

              if (guide.officialLinks.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                GuideOfficialLinksSection(links: guide.officialLinks),
              ],

              if (guide.keySteps.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: ctaLabel,
                  icon: allDone
                      ? Icons.verified_rounded
                      : Icons.play_arrow_rounded,
                  expand: true,
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.guideWalkthrough,
                      arguments: guide,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                GuideInstructionsSection(
                  steps: guide.keySteps,
                  completedSteps: completedSteps,
                  onToggleStep: (index) =>
                      progress.toggleStep(guide.id, index),
                ),
              ],

              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        );
      },
    );
  }
}
