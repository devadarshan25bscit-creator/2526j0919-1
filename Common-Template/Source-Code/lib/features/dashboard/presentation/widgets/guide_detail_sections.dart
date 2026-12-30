import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Displays the plain-English purpose of a form guide.
class GuidePurposeSection extends StatelessWidget {
  const GuidePurposeSection({
    super.key,
    required this.purpose,
  });

  final String purpose;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(
          title: 'Form purpose',
          subtitle: 'Why this form exists and when to use it',
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIconBadge(
                icon: Icons.info_outline_rounded,
                color: colorScheme.primary,
                backgroundColor: colorScheme.primaryContainer,
                size: 40,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(purpose, style: textTheme.bodyLarge),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Displays eligibility criteria in a scannable rounded card.
class GuideEligibilitySection extends StatelessWidget {
  const GuideEligibilitySection({
    super.key,
    required this.items,
  });

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(
          title: 'Eligibility',
          subtitle: 'Who can apply using this form',
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) ...[
                  const SizedBox(height: AppSpacing.xs + 2),
                  Divider(color: palette.border),
                  const SizedBox(height: AppSpacing.xs + 2),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: palette.success.foreground,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(items[i], style: textTheme.bodyLarge),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Interactive checklist allowing users to tick off required documents.
class GuideDocumentsSection extends StatelessWidget {
  const GuideDocumentsSection({
    super.key,
    required this.documents,
    required this.checkedIndices,
    required this.onToggle,
    required this.accentColor,
    required this.accentBackground,
  });

  final List<String> documents;
  final Set<int> checkedIndices;
  final ValueChanged<int> onToggle;
  final Color accentColor;
  final Color accentBackground;

  @override
  Widget build(BuildContext context) {
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Required documents',
          subtitle: 'Tap each item as you gather it',
          trailing: StatusBadge(
            label: '${checkedIndices.length}/${documents.length} ready',
            color: accentColor,
            backgroundColor: accentBackground,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Column(
            children: [
              for (var i = 0; i < documents.length; i++) ...[
                if (i > 0) Divider(color: palette.border),
                InkWell(
                  onTap: () => onToggle(i),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          checkedIndices.contains(i)
                              ? Icons.check_box_rounded
                              : Icons.check_box_outline_blank_rounded,
                          size: 22,
                          color: checkedIndices.contains(i)
                              ? palette.success.foreground
                              : palette.textTertiary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            documents[i],
                            style: textTheme.bodyLarge?.copyWith(
                              decoration: checkedIndices.contains(i)
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: checkedIndices.contains(i)
                                  ? palette.textTertiary
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Side-by-side (or stacked on narrow widths) cards for Fees and Deadlines.
class GuideFeesAndDeadlinesSection extends StatelessWidget {
  const GuideFeesAndDeadlinesSection({
    super.key,
    required this.feeSummary,
    required this.deadlineInfo,
  });

  final String feeSummary;
  final String deadlineInfo;

  @override
  Widget build(BuildContext context) {
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    Widget buildInfoCard({
      required String title,
      required String body,
      required IconData icon,
      required SemanticTone tone,
    }) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppIconBadge(
                  icon: icon,
                  color: tone.foreground,
                  backgroundColor: tone.background,
                  size: 36,
                  iconSize: 18,
                  borderRadius: AppSpacing.radiusSm,
                ),
                const SizedBox(width: AppSpacing.xs + 2),
                Expanded(
                  child: Text(title, style: textTheme.titleSmall),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(body, style: textTheme.bodyMedium),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final feeCard = buildInfoCard(
          title: 'Fees',
          body: feeSummary,
          icon: Icons.payments_outlined,
          tone: palette.info,
        );
        final deadlineCard = buildInfoCard(
          title: 'Deadlines',
          body: deadlineInfo,
          icon: Icons.event_available_outlined,
          tone: palette.warning,
        );

        if (constraints.maxWidth >= 520) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: feeCard),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: deadlineCard),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            feeCard,
            const SizedBox(height: AppSpacing.sm),
            deadlineCard,
          ],
        );
      },
    );
  }
}

/// Official portal links with one-tap Copy URL confirmation.
class GuideOfficialLinksSection extends StatelessWidget {
  const GuideOfficialLinksSection({
    super.key,
    required this.links,
  });

  final List<OfficialLink> links;

  Future<void> _copyLink(BuildContext context, OfficialLink link) async {
    await Clipboard.setData(ClipboardData(text: link.url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${link.url}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(
          title: 'Official links',
          subtitle: 'Always verify regional details on official portals',
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < links.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          AppCard(
            onTap: () => _copyLink(context, links[i]),
            child: Row(
              children: [
                AppIconBadge(
                  icon: Icons.public_rounded,
                  color: colorScheme.secondary,
                  backgroundColor: colorScheme.secondaryContainer,
                  size: 40,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        links[i].label,
                        style: textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        links[i].url,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (links[i].note != null)
                        Text(
                          links[i].note!,
                          style: textTheme.bodySmall?.copyWith(
                            color: palette.textTertiary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Copy ${links[i].label} link',
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: palette.textTertiary,
                  ),
                  onPressed: () => _copyLink(context, links[i]),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Numbered step-by-step application instructions with live completion toggles.
class GuideInstructionsSection extends StatelessWidget {
  const GuideInstructionsSection({
    super.key,
    required this.steps,
    this.completedSteps = const <int>{},
    this.onToggleStep,
  });

  final List<String> steps;
  final Set<int> completedSteps;
  final ValueChanged<int>? onToggleStep;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final fraction = steps.isEmpty ? 0.0 : completedSteps.length / steps.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Application instructions',
          subtitle: 'Tap a step to mark it complete',
          trailing: StatusBadge(
            label: '${completedSteps.length}/${steps.length} done',
            color: completedSteps.length == steps.length && steps.isNotEmpty
                ? palette.success.foreground
                : colorScheme.primary,
            backgroundColor:
                completedSteps.length == steps.length && steps.isNotEmpty
                ? palette.success.background
                : colorScheme.primaryContainer,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 5,
            backgroundColor: palette.surfaceMuted,
            valueColor: AlwaysStoppedAnimation<Color>(
              completedSteps.length == steps.length && steps.isNotEmpty
                  ? palette.success.foreground
                  : colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < steps.length; i++) ...[
          AppCard(
            onTap: onToggleStep == null ? null : () => onToggleStep!(i),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: completedSteps.contains(i)
                        ? palette.success.background
                        : colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: completedSteps.contains(i)
                      ? Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: palette.success.foreground,
                        )
                      : Text(
                          '${i + 1}',
                          style: textTheme.labelLarge?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    steps[i],
                    style: textTheme.bodyLarge?.copyWith(
                      color: completedSteps.contains(i)
                          ? palette.textTertiary
                          : null,
                      decoration: completedSteps.contains(i)
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (i < steps.length - 1) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
