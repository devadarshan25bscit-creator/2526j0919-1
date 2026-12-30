import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_shadows.dart';
import 'package:formly/core/theme/formly_palette.dart';

enum AppCardVariant { elevated, outlined, tonal, gradient }

/// Rounded surface card supporting subtle shadows, borders, tonal fills,
/// and Formly's signature indigo-to-blue gradient variant.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.variant = AppCardVariant.elevated,
    this.borderRadius = AppSpacing.radiusLg,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final AppCardVariant variant;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = FormlyPalette.of(context);
    final radius = BorderRadius.circular(borderRadius);

    final decoration = switch (variant) {
      AppCardVariant.elevated => BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: radius,
        border: Border.all(color: palette.border),
        boxShadow: AppShadows.card(theme.brightness),
      ),
      AppCardVariant.outlined => BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: radius,
        border: Border.all(color: palette.borderStrong),
      ),
      AppCardVariant.tonal => BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: radius,
        border: Border.all(color: palette.border),
      ),
      AppCardVariant.gradient => BoxDecoration(
        gradient: palette.brandGradient,
        borderRadius: radius,
        boxShadow: AppShadows.elevated(theme.brightness),
      ),
    };

    return DecoratedBox(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
