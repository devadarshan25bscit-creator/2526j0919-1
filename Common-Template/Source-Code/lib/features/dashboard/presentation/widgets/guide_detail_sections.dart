import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/features/dashboard/presentation/controllers/document_checklist_controller.dart';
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

/// Interactive checklist allowing users to mark each required document as
/// Ready, Missing, or Not Applicable (N/A), with live readiness summary.
class GuideDocumentsSection extends StatelessWidget {
  const GuideDocumentsSection({
    super.key,
    required this.guideId,
    required this.documents,
    required this.controller,
  });

  final String guideId;
  final List<String> documents;
  final DocumentChecklistController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final ready = controller.readyCount(guideId);
        final missing = controller.missingCount(guideId);
        final na = controller.notApplicableCount(guideId);
        final applicable = controller.applicableTotal(guideId, documents.length);
        final fraction = controller.progressFor(guideId, documents.length);
        final hasSelection = controller.hasAnySelection(guideId);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSectionHeader(
              title: 'Required documents',
              subtitle: 'Mark each item Ready, Missing, or Not Applicable',
              trailing: hasSelection
                  ? TextButton(
                      onPressed: () => controller.resetGuide(guideId),
                      child: const Text('Reset'),
                    )
                  : StatusBadge(
                      label: '$ready/$applicable ready',
                      color: colorScheme.primary,
                      backgroundColor: colorScheme.primaryContainer,
                    ),
            ),
            const SizedBox(height: AppSpacing.xs),
            // Summary status pills + readiness progress bar
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                StatusBadge(
                  label: '$ready Ready',
                  color: palette.success.foreground,
                  backgroundColor: palette.success.background,
                  icon: Icons.check_circle_rounded,
                ),
                StatusBadge(
                  label: '$missing Missing',
                  color: palette.danger.foreground,
                  backgroundColor: palette.danger.background,
                  icon: Icons.error_outline_rounded,
                ),
                StatusBadge(
                  label: '$na N/A',
                  color: palette.neutral.foreground,
                  backgroundColor: palette.neutral.background,
                  icon: Icons.remove_circle_outline_rounded,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs + 2),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 6,
                backgroundColor: palette.surfaceMuted,
                valueColor: AlwaysStoppedAnimation<Color>(
                  fraction >= 1 && documents.isNotEmpty
                      ? palette.success.foreground
                      : colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < documents.length; i++) ...[
              _DocumentStatusCard(
                label: documents[i],
                status: controller.statusFor(guideId, i),
                onSelect: (status) =>
                    controller.setStatus(guideId, i, status),
              ),
              if (i < documents.length - 1)
                const SizedBox(height: AppSpacing.sm),
            ],
            if (documents.isEmpty)
              AppCard(
                variant: AppCardVariant.tonal,
                child: Text(
                  'No documents listed for this guide.',
                  style: textTheme.bodyMedium,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DocumentStatusCard extends StatelessWidget {
  const _DocumentStatusCard({
    required this.label,
    required this.status,
    required this.onSelect,
  });

  final String label;
  final DocumentStatus status;
  final ValueChanged<DocumentStatus> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = FormlyPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    final (icon, iconTone) = switch (status) {
      DocumentStatus.ready => (Icons.check_circle_rounded, palette.success),
      DocumentStatus.missing => (Icons.error_outline_rounded, palette.danger),
      DocumentStatus.notApplicable => (
        Icons.remove_circle_outline_rounded,
        palette.neutral,
      ),
      DocumentStatus.pending => (
        Icons.radio_button_unchecked_rounded,
        palette.neutral,
      ),
    };

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 20,
                color: status == DocumentStatus.pending
                    ? palette.textTertiary
                    : iconTone.foreground,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: status == DocumentStatus.notApplicable
                        ? palette.textTertiary
                        : null,
                    decoration: status == DocumentStatus.notApplicable
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _StatusChoicePill(
                label: 'Ready',
                icon: Icons.check_rounded,
                selected: status == DocumentStatus.ready,
                tone: palette.success,
                onTap: () => onSelect(DocumentStatus.ready),
              ),
              _StatusChoicePill(
                label: 'Missing',
                icon: Icons.priority_high_rounded,
                selected: status == DocumentStatus.missing,
                tone: palette.danger,
                onTap: () => onSelect(DocumentStatus.missing),
              ),
              _StatusChoicePill(
                label: 'N/A',
                icon: Icons.remove_rounded,
                selected: status == DocumentStatus.notApplicable,
                tone: palette.neutral,
                onTap: () => onSelect(DocumentStatus.notApplicable),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChoicePill extends StatelessWidget {
  const _StatusChoicePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.tone,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final SemanticTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FormlyPalette.of(context);
    final radius = BorderRadius.circular(AppSpacing.radiusPill);

    return Material(
      color: selected ? tone.background : palette.surfaceMuted,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? tone.foreground : palette.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? tone.foreground : palette.textTertiary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? tone.foreground : palette.textTertiary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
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

/// Displays clearly labelled illustrative sample entries explaining commonly
/// confusing form fields in simple, everyday language.
class GuideSampleFieldsSection extends StatelessWidget {
  const GuideSampleFieldsSection({
    super.key,
    required this.fields,
  });

  final List<SampleFieldExplanation> fields;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final palette = FormlyPalette.of(context);
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(
          title: 'Sample form explanations',
          subtitle: 'Confusing fields explained in simple language',
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: palette.info.background,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: palette.info.foreground.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: palette.info.foreground,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Illustrative examples only — replace every sample value '
                  'with your own real details on official forms.',
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.info.foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < fields.length; i++) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.help_outline_rounded,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            fields[i].fieldLabel,
                            style: textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    StatusBadge(
                      label: 'Illustrative Example',
                      color: colorScheme.primary,
                      backgroundColor: colorScheme.primaryContainer,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                Text(
                  fields[i].simpleExplanation,
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                // Mock rounded form field clearly displaying the fictional sample
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SAMPLE ENTRY',
                        style: textTheme.labelSmall?.copyWith(
                          color: palette.textTertiary,
                          fontSize: 10,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        fields[i].sampleValue,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                if (fields[i].commonMistake != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xs + 2),
                    decoration: BoxDecoration(
                      color: palette.warning.background,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 16,
                          color: palette.warning.foreground,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Avoid: ${fields[i].commonMistake}',
                            style: textTheme.bodySmall?.copyWith(
                              color: palette.warning.foreground,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (i < fields.length - 1) const SizedBox(height: AppSpacing.sm),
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
