import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_colors.dart';
import 'package:formly/core/theme/app_shadows.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/onboarding/domain/onboarding_page_data.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/formly_logo.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Dispatches the bespoke vector illustration for each onboarding slide.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.type,
  });

  final OnboardingIllustrationType type;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      width: double.infinity,
      child: Center(
        child: switch (type) {
          OnboardingIllustrationType.workspace => const _WorkspaceIllustration(),
          OnboardingIllustrationType.benefits => const _BenefitsIllustration(),
          OnboardingIllustrationType.understand =>
            const _UnderstandFormsIllustration(),
        },
      ),
    );
  }
}

/// Shared soft ambient canvas behind each onboarding illustration.
class _IllustrationCanvas extends StatelessWidget {
  const _IllustrationCanvas({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final palette = FormlyPalette.of(context);

    return Container(
      width: 304,
      height: 244,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF16213E), Color(0xFF1D2C56)]
              : const [AppColors.indigo50, AppColors.blue50],
        ),
        border: Border.all(color: palette.border),
      ),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -18,
            right: -18,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withValues(
                  alpha: isDark ? 0.14 : 0.08,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -22,
            left: -20,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.secondary.withValues(
                  alpha: isDark ? 0.14 : 0.09,
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Slide 1: Layered form workspace card with Formly logo and floating check badge.
class _WorkspaceIllustration extends StatelessWidget {
  const _WorkspaceIllustration();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = FormlyPalette.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return _IllustrationCanvas(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Back card rotated slightly for layered depth.
          Transform.rotate(
            angle: -0.07,
            child: Container(
              width: 184,
              height: 162,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceMuted : AppColors.indigo100,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.border),
              ),
            ),
          ),
          // Primary foreground form card.
          Container(
            width: 196,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.border),
              boxShadow: AppShadows.elevated(theme.brightness),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const FormlyLogoMark(size: 32),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SkeletonBar(
                            width: 82,
                            height: 9,
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.78,
                            ),
                          ),
                          const SizedBox(height: 5),
                          _SkeletonBar(
                            width: 54,
                            height: 6,
                            color: palette.borderStrong,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _MockFieldRow(
                  filled: true,
                  accentColor: theme.colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.xs),
                _MockFieldRow(
                  filled: false,
                  accentColor: theme.colorScheme.secondary,
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: palette.brandGradient,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: const _SkeletonBar(
                      width: 34,
                      height: 5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Floating verified check badge.
          Positioned(
            top: 18,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: palette.success.background,
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 3,
                ),
                boxShadow: AppShadows.card(theme.brightness),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 16,
                color: palette.success.foreground,
              ),
            ),
          ),
          // Floating sparkle chip.
          Positioned(
            bottom: 18,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: palette.border),
                boxShadow: AppShadows.card(theme.brightness),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 13,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Ready',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 2: Mini analytics dashboard showcasing Formly's benefits and clarity.
class _BenefitsIllustration extends StatelessWidget {
  const _BenefitsIllustration();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = FormlyPalette.of(context);
    const barHeights = [0.38, 0.56, 0.48, 0.78, 0.66, 0.94];

    return _IllustrationCanvas(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 240,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.border),
              boxShadow: AppShadows.elevated(theme.brightness),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppIconBadge(
                      icon: Icons.insights_rounded,
                      size: 32,
                      iconSize: 16,
                      borderRadius: AppSpacing.radiusSm,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '160 Responses',
                            style: theme.textTheme.labelLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Last 7 days',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.textTertiary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 76,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < barHeights.length; i++)
                        Container(
                          width: 20,
                          height: 72 * barHeights[i],
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            gradient: i == barHeights.length - 1
                                ? palette.brandGradient
                                : null,
                            color: i == barHeights.length - 1
                                ? null
                                : theme.colorScheme.primary.withValues(
                                    alpha: 0.16 + (i * 0.08),
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Top-right trend pill.
          Positioned(
            top: 20,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: palette.success.background,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 2,
                ),
                boxShadow: AppShadows.card(theme.brightness),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.trending_up_rounded,
                    size: 14,
                    color: palette.success.foreground,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '+28%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: palette.success.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom-left speed badge.
          Positioned(
            bottom: 18,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: palette.border),
                boxShadow: AppShadows.card(theme.brightness),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bolt_rounded,
                    size: 14,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Fast review',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 3: Annotated anatomy card showing how to read and understand a form.
class _UnderstandFormsIllustration extends StatelessWidget {
  const _UnderstandFormsIllustration();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = FormlyPalette.of(context);

    return _IllustrationCanvas(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 244,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.border),
              boxShadow: AppShadows.elevated(theme.brightness),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppIconBadge(
                      icon: Icons.check_circle_rounded,
                      color: palette.success.foreground,
                      backgroundColor: palette.success.background,
                      size: 32,
                      iconSize: 16,
                      borderRadius: AppSpacing.radiusSm,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: _SkeletonBar(
                        width: 60,
                        height: 9,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.78,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: StatusBadge(
                          label: 'Active',
                          color: palette.success.foreground,
                          backgroundColor: palette.success.background,
                          showDot: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _SkeletonBar(
                  width: 168,
                  height: 6,
                  color: palette.borderStrong,
                ),
                const SizedBox(height: 6),
                _SkeletonBar(
                  width: 120,
                  height: 6,
                  color: palette.border,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _MiniInfoTag(
                      icon: Icons.view_agenda_outlined,
                      label: '6 fields',
                      color: theme.colorScheme.primary,
                      backgroundColor: theme.colorScheme.primaryContainer,
                    ),
                    _MiniInfoTag(
                      icon: Icons.inbox_outlined,
                      label: '48 replies',
                      color: theme.colorScheme.secondary,
                      backgroundColor: theme.colorScheme.secondaryContainer,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Magnifying search bubble for "Instant search & filter".
          Positioned(
            bottom: 18,
            right: 16,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: palette.brandGradient,
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 3,
                ),
                boxShadow: AppShadows.brandGlow(theme.colorScheme.primary),
              ),
              child: const Icon(
                Icons.search_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
          // Top-left guide label.
          Positioned(
            top: 20,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 2,
                ),
                boxShadow: AppShadows.card(theme.brightness),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    size: 13,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '1-glance summary',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MockFieldRow extends StatelessWidget {
  const _MockFieldRow({
    required this.filled,
    required this.accentColor,
  });

  final bool filled;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final palette = FormlyPalette.of(context);
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXs + 2),
        border: Border.all(
          color: filled ? accentColor.withValues(alpha: 0.45) : palette.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? accentColor : palette.borderStrong,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          _SkeletonBar(
            width: filled ? 84 : 62,
            height: 6,
            color: filled
                ? accentColor.withValues(alpha: 0.38)
                : palette.borderStrong,
          ),
        ],
      ),
    );
  }
}

class _MiniInfoTag extends StatelessWidget {
  const _MiniInfoTag({
    required this.icon,
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
    );
  }
}
