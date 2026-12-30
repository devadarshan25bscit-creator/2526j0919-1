import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_shadows.dart';

/// Visual presentation style for [AppIconBadge].
enum AppIconBadgeStyle { tonal, gradient, solid }

/// Rounded icon container used across headers, cards, stat tiles, and empty states.
class AppIconBadge extends StatelessWidget {
  const AppIconBadge({
    super.key,
    required this.icon,
    this.size = 44,
    this.iconSize = AppSpacing.iconMd,
    this.style = AppIconBadgeStyle.tonal,
    this.color,
    this.backgroundColor,
    this.gradient,
    this.borderRadius,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final AppIconBadgeStyle style;
  final Color? color;
  final Color? backgroundColor;
  final Gradient? gradient;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = borderRadius ?? AppSpacing.radiusMd;

    final resolvedBg = switch (style) {
      AppIconBadgeStyle.tonal =>
        backgroundColor ?? colorScheme.primaryContainer,
      AppIconBadgeStyle.solid => backgroundColor ?? colorScheme.primary,
      AppIconBadgeStyle.gradient => null,
    };

    final resolvedFg = switch (style) {
      AppIconBadgeStyle.tonal => color ?? colorScheme.primary,
      AppIconBadgeStyle.solid => color ?? colorScheme.onPrimary,
      AppIconBadgeStyle.gradient => color ?? Colors.white,
    };

    final resolvedGradient = style == AppIconBadgeStyle.gradient
        ? (gradient ??
              LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colorScheme.primary, colorScheme.secondary],
              ))
        : null;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: resolvedBg,
        gradient: resolvedGradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: style == AppIconBadgeStyle.gradient
            ? AppShadows.brandGlow(colorScheme.primary)
            : null,
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: resolvedFg,
      ),
    );
  }
}
