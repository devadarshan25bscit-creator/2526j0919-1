import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_colors.dart';
import 'package:formly/core/theme/app_shadows.dart';

/// Visual surface style for [FormlyLogoMark].
enum FormlyLogoVariant {
  /// Signature indigo-to-blue gradient badge with white "F" and sky-blue check.
  branded,

  /// Pure white badge with indigo "F" and blue check (ideal on dark/gradient backgrounds).
  light,

  /// Deep indigo-slate badge with white "F" and sky-blue check.
  dark,

  /// Transparent glyph only (used inside custom containers or splash rings).
  glyphOnly,
}

/// Bespoke vector brand mark for Formly: a geometric "F" built from rounded
/// form bars paired with a trustworthy completion checkmark.
class FormlyLogoMark extends StatelessWidget {
  const FormlyLogoMark({
    super.key,
    this.size = 44,
    this.variant = FormlyLogoVariant.branded,
    this.showShadow = false,
  });

  final double size;
  final FormlyLogoVariant variant;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.26;
    final boxShadow = switch (variant) {
      FormlyLogoVariant.branded when showShadow =>
        AppShadows.brandGlow(AppColors.indigo600),
      FormlyLogoVariant.light when showShadow => const [
        BoxShadow(
          color: Color(0x330B1120),
          blurRadius: 28,
          offset: Offset(0, 12),
        ),
      ],
      FormlyLogoVariant.dark when showShadow =>
        AppShadows.elevated(Brightness.dark),
      _ => null,
    };

    return Semantics(
      label: '${AppConstants.appName} logo',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: boxShadow,
        ),
        child: CustomPaint(
          painter: _FormlyLogoPainter(variant: variant),
        ),
      ),
    );
  }
}

class _FormlyLogoPainter extends CustomPainter {
  const _FormlyLogoPainter({required this.variant});

  final FormlyLogoVariant variant;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100.0;
    final rect = Offset.zero & size;
    final cornerRadius = Radius.circular(26 * s);
    final outerRRect = RRect.fromRectAndRadius(rect, cornerRadius);

    // Draw background badge except for glyphOnly variant.
    if (variant != FormlyLogoVariant.glyphOnly) {
      final bgPaint = Paint()..isAntiAlias = true;
      switch (variant) {
        case FormlyLogoVariant.branded:
          bgPaint.shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.indigo800,
              AppColors.indigo600,
              AppColors.blue600,
            ],
          ).createShader(rect);
        case FormlyLogoVariant.light:
          bgPaint.color = AppColors.white;
        case FormlyLogoVariant.dark:
          bgPaint.color = AppColors.darkSurfaceMuted;
        case FormlyLogoVariant.glyphOnly:
          break;
      }
      canvas.drawRRect(outerRRect, bgPaint);

      // Subtle inner hairline highlight for depth and polish.
      if (variant == FormlyLogoVariant.branded ||
          variant == FormlyLogoVariant.dark) {
        final highlightPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6 * s
          ..color = Colors.white.withValues(alpha: 0.18);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect.deflate(0.8 * s),
            Radius.circular(25.2 * s),
          ),
          highlightPaint,
        );
      }
    }

    // Resolve glyph colors.
    final isLightSurface = variant == FormlyLogoVariant.light;
    final primaryGlyphColor = isLightSurface
        ? AppColors.indigo700
        : AppColors.white;
    final accentColor = isLightSurface
        ? AppColors.blue600
        : const Color(0xFFBAE6FD);

    final glyphPaint = Paint()
      ..color = primaryGlyphColor
      ..isAntiAlias = true;

    // Geometric "F" constructed from crisp rounded form-field bars.
    // Vertical stem
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(25 * s, 21 * s, 38.5 * s, 79 * s),
        Radius.circular(6.75 * s),
      ),
      glyphPaint,
    );
    // Top bar (header field)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(25 * s, 21 * s, 75 * s, 34.5 * s),
        Radius.circular(6.75 * s),
      ),
      glyphPaint,
    );
    // Middle bar (input field)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(25 * s, 43 * s, 61.5 * s, 56 * s),
        Radius.circular(6.5 * s),
      ),
      glyphPaint,
    );

    // Trustworthy completion checkmark accent on bottom-right.
    final checkPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.4 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final checkPath = Path()
      ..moveTo(50.5 * s, 68.5 * s)
      ..lineTo(59.0 * s, 76.5 * s)
      ..lineTo(75.5 * s, 59.5 * s);
    canvas.drawPath(checkPath, checkPaint);
  }

  @override
  bool shouldRepaint(covariant _FormlyLogoPainter oldDelegate) {
    return oldDelegate.variant != variant;
  }
}

/// Consistent horizontal logo + wordmark lockup for headers, about cards,
/// and splash displays.
class FormlyWordmark extends StatelessWidget {
  const FormlyWordmark({
    super.key,
    this.logoSize = 36,
    this.variant = FormlyLogoVariant.branded,
    this.subtitle,
    this.titleColor,
    this.subtitleColor,
    this.titleStyle,
    this.showShadow = false,
  });

  final double logoSize;
  final FormlyLogoVariant variant;
  final String? subtitle;
  final Color? titleColor;
  final Color? subtitleColor;
  final TextStyle? titleStyle;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final resolvedTitleStyle = (titleStyle ?? textTheme.titleLarge)?.copyWith(
      color: titleColor,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FormlyLogoMark(
          size: logoSize,
          variant: variant,
          showShadow: showShadow,
        ),
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConstants.appName,
              style: resolvedTitleStyle,
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: textTheme.labelSmall?.copyWith(
                  color: subtitleColor ??
                      Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
